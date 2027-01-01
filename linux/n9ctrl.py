#!/usr/bin/python3
"""
N9Ctrl para Linux - app nativo em Qt Quick para o AKG N9 Hybrid, com o tema da versao Windows.

    n9ctrl              abre a janela
    n9ctrl --bandeja    inicia escondido na bandeja (usado ao iniciar com a sessao)
"""
import json
import logging
import os
import signal
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from logging.handlers import RotatingFileHandler
from pathlib import Path

AQUI = Path(__file__).resolve().parent
sys.path.insert(0, str(AQUI.parent))      # n9core.py fica um nivel acima

from PyQt6.QtCore import QLocale, QObject, QRectF, Qt, QTimer, QUrl, pyqtProperty, pyqtSignal, pyqtSlot  # noqa: E402
from PyQt6.QtGui import (QAction, QActionGroup, QColor, QFont, QFontDatabase, QIcon, QPainter,  # noqa: E402
                         QPainterPath, QPen, QPixmap, QTransform)  # noqa: E402
from PyQt6.QtNetwork import QLocalServer, QLocalSocket  # noqa: E402
from PyQt6.QtQml import QQmlApplicationEngine  # noqa: E402
from PyQt6.QtWidgets import QApplication, QMenu, QSystemTrayIcon  # noqa: E402

from textos import tradutor  # noqa: E402

APP_ID = "io.github.johnsigma.n9ctrl"
ICONE = AQUI / "icone.svg"
FONTES = AQUI.parent / "ui" / "fonts"         # as mesmas da versao Windows
MODOS = (("anc", "Noise cancelling"), ("ambiente", "Ambient sound"), ("off", "Off"))
PADRAO = {"fechar_para_bandeja": True, "notificar_bateria": True}
IDIOMAS = ("en", "pt")
log = logging.getLogger("n9ctrl")


def pasta_xdg(var, padrao):
    base = os.environ.get(var, "")
    return Path(base) if os.path.isabs(base) else Path.home() / padrao


PASTA_CONFIG = pasta_xdg("XDG_CONFIG_HOME", ".config")
CONFIG = PASTA_CONFIG / "n9ctrl" / "config.json"
INICIO = PASTA_CONFIG / "autostart" / f"{APP_ID}.desktop"
LOG = pasta_xdg("XDG_STATE_HOME", ".local/state") / "n9ctrl" / "log.txt"


# ---------------------------------------------------------------- sistema
def comando_inicio():
    if AQUI.is_relative_to("/usr"):
        return "n9ctrl --bandeja"
    return f'"{sys.executable}" "{AQUI / "n9ctrl.py"}" --bandeja'


def iniciar_com_sessao(ligar):
    if not ligar:
        INICIO.unlink(missing_ok=True)
        return
    INICIO.parent.mkdir(parents=True, exist_ok=True)
    INICIO.write_text("[Desktop Entry]\nType=Application\nName=N9Ctrl\n"
                      f"Exec={comando_inicio()}\nIcon={APP_ID}\nX-KDE-autostart-after=panel\n", encoding="utf-8")


def sem_permissao():
    """True se o dongle esta conectado mas o usuario nao pode abri-lo (falta a regra udev)."""
    for h in Path("/sys/class/hidraw").glob("hidraw*"):
        try:
            if ":00000ECB:000020D9" in (h / "device/uevent").read_text():
                return not os.access(f"/dev/{h.name}", os.R_OK | os.W_OK)
        except OSError:
            pass
    return False


class Config(dict):
    def __init__(self):
        super().__init__(PADRAO)
        try:
            lido = json.loads(CONFIG.read_text(encoding="utf-8"))
            self.update({k: bool(lido[k]) for k in PADRAO if k in lido})
            if lido.get("idioma") in IDIOMAS:      # sem escolha: segue o sistema
                self["idioma"] = lido["idioma"]
        except FileNotFoundError:
            pass
        except (OSError, ValueError, TypeError):
            log.exception("config")

    def salvar(self):
        CONFIG.parent.mkdir(parents=True, exist_ok=True)
        tmp = CONFIG.with_suffix(".tmp")
        tmp.write_text(json.dumps(self, indent=2), encoding="utf-8")
        tmp.replace(CONFIG)


# ---------------------------------------------------------------- ponte entre o fone e a interface
class Controle(QObject):
    """O N9 trabalha em threads proprias; tudo volta para a interface por sinais do Qt."""

    mudou = pyqtSignal()
    ajustesMudou = pyqtSignal()
    ocupadoMudou = pyqtSignal()
    idiomaMudou = pyqtSignal()
    concluido = pyqtSignal(bool)
    _recebido = pyqtSignal(object)
    _terminou = pyqtSignal(bool)

    def __init__(self, idioma_sistema, criar_n9):
        super().__init__()
        self._ocupado = False
        self._sem_permissao = False
        self.config = Config()
        self._idioma = self.config.get("idioma") or ("pt" if idioma_sistema.lower().startswith("pt") else "en")
        self._t = tradutor(self._idioma)
        self._fila = ThreadPoolExecutor(max_workers=1, thread_name_prefix="comando")
        self._recebido.connect(self._ao_receber)
        self._terminou.connect(self._ao_terminar)
        self._estado = {"dongle": False, "fone": False, "bateria": None, "modo": None, "rec": {}}
        self.n9 = criar_n9(self._recebido.emit)
        self._relogio = QTimer(self, interval=3000)
        self._relogio.timeout.connect(self._conferir_permissao)
        self._relogio.start()
        self._conferir_permissao()

    def _ao_receber(self, estado):
        self._estado = estado
        self._conferir_permissao()
        self.mudou.emit()

    def _conferir_permissao(self):
        novo = not self._estado["dongle"] and sem_permissao()
        if novo != self._sem_permissao:
            self._sem_permissao = novo
            self.mudou.emit()

    def _ao_terminar(self, ok):
        self._ocupado = False
        self.ocupadoMudou.emit()
        self.concluido.emit(ok)

    def _executar(self, f, *args):
        if self._ocupado:
            return
        self._ocupado = True
        self.ocupadoMudou.emit()

        def tarefa():
            ok = False
            try:
                ok = bool(f(*args))
            except Exception:
                log.exception("comando")
            self._terminou.emit(ok)
        self._fila.submit(tarefa)

    # ------------------------------------------------------------ usado pelo QML
    @pyqtProperty("QVariantMap", notify=mudou)
    def estado(self):
        return self._estado

    @pyqtProperty(str, notify=mudou)
    def situacao(self):
        if self._sem_permissao:
            return "permissao"
        if not self._estado["dongle"]:
            return "dongle"
        return "ok" if self._estado["fone"] else "fone"

    @pyqtProperty(bool, notify=ocupadoMudou)
    def ocupado(self):
        return self._ocupado

    @pyqtProperty("QVariantMap", notify=ajustesMudou)
    def ajustes(self):
        return dict(self.config, iniciar_com_sessao=INICIO.exists())

    @pyqtProperty(str, notify=idiomaMudou)
    def idioma(self):
        return self._idioma

    @pyqtSlot(str, result=bool)
    def definirIdioma(self, idioma):
        if idioma not in IDIOMAS:
            return False
        self.config["idioma"] = idioma
        try:
            self.config.salvar()
        except OSError:
            log.exception("idioma")
            return False
        self._idioma, self._t = idioma, tradutor(idioma)
        self.idiomaMudou.emit()
        return True

    @pyqtSlot(str, result=str)
    def t(self, s):
        return self._t(s)

    @pyqtSlot(str)
    def definirModo(self, modo):
        self._executar(self.n9.definir_modo, modo)

    @pyqtSlot(str, "QVariant")
    def definir(self, chave, valor):
        if hasattr(valor, "toVariant"):       # objeto JavaScript chega como QJSValue
            valor = valor.toVariant()
        if isinstance(valor, dict):
            valor = {k: int(v) for k, v in valor.items()}
        else:
            valor = int(valor)
        self._executar(self.n9.definir_recurso, chave, valor)

    @pyqtSlot(str, bool, result=bool)
    def ajustar(self, chave, valor):
        try:
            if chave == "iniciar_com_sessao":
                iniciar_com_sessao(valor)
            elif chave in PADRAO:
                self.config[chave] = valor
                self.config.salvar()
            else:
                return False
        except OSError:
            log.exception("ajuste %s", chave)
            return False
        finally:
            self.ajustesMudou.emit()
        return True

    @pyqtSlot(bool)
    def janelaVisivel(self, sim):
        self.n9.janela_aberta = sim           # janela aberta -> consulta mais vezes
        if sim:
            self.n9.acordar.set()


# ---------------------------------------------------------------- bandeja
COR_MODO = {"anc": "#ff2a6d", "ambiente": "#05d9e8", "off": "#9384c4"}


def desenhar_icone(bateria, modo):
    """Fone na cor do modo e, embaixo, a porcentagem da bateria (sem fone, so o desenho)."""
    icone = QIcon()
    numero = QPainterPath()
    if bateria is not None:
        fonte = QFont("Chakra Petch", 40)
        fonte.setWeight(QFont.Weight.Bold)
        numero.addText(0, 0, fonte, str(bateria))
    for tam in (16, 22, 24, 32, 44, 48, 64, 96, 128):
        pix = QPixmap(tam, tam)
        pix.fill(Qt.GlobalColor.transparent)
        p = QPainter(pix)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        p.scale(tam / 64, tam / 64)
        p.setPen(Qt.PenStyle.NoPen)
        p.setBrush(QColor("#05010c"))
        p.drawRoundedRect(QRectF(0, 0, 64, 64), 12, 12)
        p.save()
        if bateria is None:                    # fone grande, no centro
            p.translate(0, 8)
        else:                                  # fone na metade de cima
            p.translate(12, 1)
            p.scale(.625, .625)
        caneta = QPen(QColor("#b967ff"), 6)
        caneta.setCapStyle(Qt.PenCapStyle.RoundCap)
        p.setPen(caneta)
        p.setBrush(Qt.BrushStyle.NoBrush)
        p.drawArc(QRectF(13, 5, 38, 42), 0, 180 * 16)
        p.setPen(Qt.PenStyle.NoPen)
        p.setBrush(QColor(COR_MODO.get(modo, "#b967ff")))
        p.drawRoundedRect(QRectF(6, 25, 15, 21), 5, 5)
        p.drawRoundedRect(QRectF(43, 25, 15, 21), 5, 5)
        p.restore()
        if bateria is not None:
            r = numero.boundingRect()
            esc = min(56 / r.width(), 27 / r.height())
            t = QTransform.fromTranslate(32, 47.5).scale(esc, esc).translate(-r.center().x(), -r.center().y())
            p.setBrush(QColor("#ff4d6d" if bateria <= 15 else "#ffffff"))
            p.drawPath(t.map(numero))
        p.end()
        icone.addPixmap(pix)
    return icone


class Bandeja(QObject):
    def __init__(self, ctl, alternar, abrir, sair):
        super().__init__()
        self.ctl, self.t = ctl, ctl.t
        self._avisou = False
        self._desenho = (None, None)
        self.icone = QSystemTrayIcon(desenhar_icone(None, None))
        self.menu = QMenu()
        self.resumo = self.menu.addAction("")
        self.resumo.setEnabled(False)
        self.menu.addSeparator()
        grupo = QActionGroup(self)
        self.modos = {}
        for m, nome in MODOS:
            a = QAction(self.menu, checkable=True)
            a.triggered.connect(lambda _=False, m=m: ctl.definirModo(m))
            grupo.addAction(a)
            self.menu.addAction(a)
            self.modos[m] = a
        self.menu.addSeparator()
        self.abrir = self.menu.addAction(QIcon.fromTheme("window"), "")
        self.abrir.triggered.connect(lambda: abrir())
        self.sair = self.menu.addAction(QIcon.fromTheme("application-exit"), "")
        self.sair.triggered.connect(lambda: sair())
        self.icone.setContextMenu(self.menu)
        self.icone.activated.connect(
            lambda r: alternar() if r == QSystemTrayIcon.ActivationReason.Trigger else None)
        ctl.mudou.connect(self.atualizar)
        ctl.concluido.connect(self.atualizar)
        ctl.idiomaMudou.connect(self.traduzir)
        self.traduzir()
        self.icone.show()

    def traduzir(self):
        for m, nome in MODOS:
            self.modos[m].setText(self.t(nome))
        self.abrir.setText(self.t("Open N9Ctrl"))
        self.sair.setText(self.t("Exit"))
        self.atualizar()

    def atualizar(self, *_):
        e, sit = self.ctl.estado, self.ctl.situacao
        bateria = e.get("bateria") if sit == "ok" else None
        if sit == "ok":
            partes = [f"{bateria}%"] if bateria is not None else []
            partes += [self.t(nome) for m, nome in MODOS if m == e.get("modo")]
            texto = " · ".join(partes) or self.t("Connected")
        else:
            texto = self.t({"permissao": "No access to the dongle", "dongle": "Dongle not found",
                            "fone": "Headset off"}[sit])
        desenho = (bateria, e.get("modo") if sit == "ok" else None)
        if desenho != self._desenho:
            self._desenho = desenho
            self.icone.setIcon(desenhar_icone(*desenho))
        self.resumo.setText(f"AKG N9 Hybrid: {texto}")
        self.icone.setToolTip(f"AKG N9 Hybrid\n{texto}")
        for m, a in self.modos.items():
            a.setEnabled(sit == "ok")
            a.setChecked(sit == "ok" and m == e.get("modo"))
        if bateria is None:
            return
        if bateria > 25:
            self._avisou = False
        elif bateria <= 15 and not self._avisou and self.ctl.config["notificar_bateria"]:
            self._avisou = True
            self.icone.showMessage(self.t("Low battery"), self.t("Headset battery at {b}%.").format(b=bateria),
                                   QIcon.fromTheme("battery-low"))


# ---------------------------------------------------------------- app
def configurar_log():
    LOG.parent.mkdir(parents=True, exist_ok=True)
    h = RotatingFileHandler(LOG, maxBytes=256_000, backupCount=1, encoding="utf-8")
    h.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(threadName)s: %(message)s"))
    log.setLevel(logging.INFO)
    log.addHandler(h)
    threading.excepthook = lambda a: log.error("erro na thread", exc_info=(a.exc_type, a.exc_value, a.exc_traceback))


def outra_instancia(nome):
    """Se o app ja esta aberto, pede para ele mostrar a janela (com a permissao de foco do Wayland)."""
    s = QLocalSocket()
    s.connectToServer(nome)
    if not s.waitForConnected(500):
        return False
    s.write((os.environ.get("XDG_ACTIVATION_TOKEN", "") + "\n").encode())
    s.waitForBytesWritten(500)
    s.disconnectFromServer()
    return True


def main():
    signal.signal(signal.SIGINT, signal.SIG_DFL)
    token = os.environ.get("XDG_ACTIVATION_TOKEN", "")    # o Qt apaga a variavel ao iniciar
    os.environ["QT_QUICK_CONTROLS_STYLE"] = "Basic"       # os controles sao desenhados pelo app
    app = QApplication([sys.argv[0]])
    app.setApplicationName("n9ctrl")
    app.setApplicationDisplayName("N9Ctrl")
    app.setDesktopFileName(APP_ID)
    app.setWindowIcon(QIcon(str(ICONE)))
    app.setQuitOnLastWindowClosed(False)
    app.setProperty("KDE_COLOR_SCHEME_PATH", str(AQUI / "N9Ctrl.colors"))     # cores da barra de titulo

    if token:
        os.environ["XDG_ACTIVATION_TOKEN"] = token
    nome = os.path.join(os.environ.get("XDG_RUNTIME_DIR") or str(CONFIG.parent), "n9ctrl.sock")
    if outra_instancia(nome):
        return 0
    configurar_log()
    log.info("iniciando (python %s)", sys.version.split()[0])
    CONFIG.parent.mkdir(parents=True, exist_ok=True)
    QLocalServer.removeServer(nome)
    servidor = QLocalServer()
    servidor.setSocketOptions(QLocalServer.SocketOption.UserAccessOption)
    if not servidor.listen(nome):
        log.error("instancia unica: %s", servidor.errorString())

    for f in sorted(FONTES.glob("*.woff2")):
        if QFontDatabase.addApplicationFont(str(f)) < 0:
            log.warning("fonte nao carregou: %s", f.name)

    from n9core import N9
    ctl = Controle(QLocale.system().name(), N9)
    motor = QQmlApplicationEngine()
    motor.rootContext().setContextProperty("ctl", ctl)
    motor.load(QUrl.fromLocalFile(str(AQUI / "qml" / "Main.qml")))
    if not motor.rootObjects():
        log.error("a interface QML nao carregou")
        return 1
    janela = motor.rootObjects()[0]
    tem_bandeja = QSystemTrayIcon.isSystemTrayAvailable()

    def abrir():
        janela.show()
        janela.raise_()
        janela.requestActivate()

    def alternar():
        janela.hide() if janela.isActive() else abrir()

    def segunda():
        s = servidor.nextPendingConnection()

        def ler():
            tk = bytes(s.readAll()).decode(errors="ignore").strip()
            if tk:
                os.environ["XDG_ACTIVATION_TOKEN"] = tk
            abrir()
            s.deleteLater()
        if s.bytesAvailable() or s.waitForReadyRead(500):
            ler()

    def fechou():
        if not (ctl.config["fechar_para_bandeja"] and tem_bandeja):
            app.quit()

    servidor.newConnection.connect(segunda)
    janela.fechada.connect(fechou)
    janela.visibleChanged.connect(lambda *_: ctl.janelaVisivel(janela.isVisible()))
    bandeja = Bandeja(ctl, alternar, abrir, app.quit)
    if "--bandeja" not in sys.argv or not tem_bandeja:
        abrir()

    app.exec()
    bandeja.icone.hide()
    ctl.n9.fechar()
    logging.shutdown()
    os._exit(0)       # as threads de leitura podem estar no meio de uma espera


if __name__ == "__main__":
    sys.exit(main())
