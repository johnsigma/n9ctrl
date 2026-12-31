import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 12
    component Ajuste: Interruptor {
        id: item
        required property string chave
        checked: ctl.ajustes[chave]
        onToggled: {
            if (!ctl.ajustar(chave, checked)) janela.avisar(ctl.t("Couldn't save this setting."))
            checked = Qt.binding(() => ctl.ajustes[item.chave])
        }
    }
    Texto { text: ctl.t("Settings"); font { family: Tema.display; pixelSize: 24; weight: Font.Normal } }
    Texto {
        text: ctl.t("N9Ctrl lives in the system tray and only checks the headset from time to time.")
        color: Tema.apagado; wrapMode: Text.Wrap; Layout.fillWidth: true; Layout.bottomMargin: 8
    }
    Grupo {
        Linha {
            nome: ctl.t("Start at login"); desc: ctl.t("Opens hidden in the tray when you turn on the PC.")
            Ajuste { chave: "iniciar_com_sessao"; Accessible.name: ctl.t("Start at login") }
        }
        Linha {
            nome: ctl.t("Close to tray"); desc: ctl.t("The X hides the window. To quit for good, use Exit in the tray menu.")
            Ajuste { chave: "fechar_para_bandeja"; Accessible.name: ctl.t("Close to tray") }
        }
        Linha {
            nome: ctl.t("Low battery alert"); desc: ctl.t("Shows a notification when the headset reaches 15%.")
            Ajuste { chave: "notificar_bateria"; Accessible.name: ctl.t("Low battery alert") }
        }
    }
}
