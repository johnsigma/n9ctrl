import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 12
    component Ajuste: Interruptor {
        id: item
        required property string chave
        checked: ctl.ajustes[chave]
        onToggled: {
            if (!ctl.ajustar(chave, checked)) janela.avisar(Tema.t("Couldn't save this setting."))
            checked = Qt.binding(() => ctl.ajustes[item.chave])
        }
    }
    Texto { text: Tema.t("Settings"); font { family: Tema.display; pixelSize: 24; weight: Font.Normal } }
    Texto {
        text: Tema.t("N9Ctrl lives in the system tray and only checks the headset from time to time.")
        color: Tema.apagado; wrapMode: Text.Wrap; Layout.fillWidth: true; Layout.bottomMargin: 8
    }
    Grupo {
        Linha {
            nome: Tema.t("Start at login"); desc: Tema.t("Opens hidden in the tray when you turn on the PC.")
            Ajuste { chave: "iniciar_com_sessao"; Accessible.name: Tema.t("Start at login") }
        }
        Linha {
            nome: Tema.t("Close to tray"); desc: Tema.t("The X hides the window. To quit for good, use Exit in the tray menu.")
            Ajuste { chave: "fechar_para_bandeja"; Accessible.name: Tema.t("Close to tray") }
        }
        Linha {
            nome: Tema.t("Low battery alert"); desc: Tema.t("Shows a notification when the headset reaches 15%.")
            Ajuste { chave: "notificar_bateria"; Accessible.name: Tema.t("Low battery alert") }
        }
        Linha {
            nome: Tema.t("Language"); desc: Tema.t("Interface and tray menu language.")
            Row {
                spacing: 6
                Repeater {
                    model: [["en", "English"], ["pt", "Português"]]
                    Chip {
                        required property var modelData
                        text: modelData[1]
                        ativo: ctl.idioma === modelData[0]
                        onClicked: if (!ativo && !ctl.definirIdioma(modelData[0])) janela.avisar(Tema.t("Couldn't save this setting."))
                    }
                }
            }
        }
    }
}
