import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15


Popup {
    id: reportPopup
    property string reportText: ""
    anchors.centerIn: parent
    width: parent.width * 0.25
    height: parent.height * 0.8
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        radius: 20
        color: "#FCFAF7" // Off-white/Creamy background from screenshot
        
        
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true

            TextArea {
                id: reportArea
                text: reportPopup.reportText
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.Wrap
                font.family: "Courier"
                font.pixelSize: 14

                background: null
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            spacing: 10
            
            Button {
                id: sent_to_whatsappBtn
                Layout.fillWidth: true
                Layout.preferredWidth: 100
                Layout.preferredHeight: 50

                contentItem: Text {
                    text: "Send "
                    color: "white"
                    font.bold: true
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: saveBtn.pressed ? "#084D37" : "#0B6E4F"
                    radius: 12
                }

                onClicked: {
                    backend.send_to_whatsapp_auto()
                }
            }

            Button {
                id: saveBtn
                Layout.fillWidth: true
                Layout.preferredWidth: 100
                Layout.preferredHeight: 50

                contentItem: Text {
                    text: "Copy"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: saveBtn.pressed ? "#084D37" : "#0B6E4F"
                    radius: 12
                }

                onClicked: {
                    reportArea.selectAll()
                    reportArea.copy()
                    copyToolTip.visible = true // Show the hint
                    copyTimer.start()         // Hide it after 2 seconds
                }

                ToolTip {
                    id: copyToolTip
                    text: "تم النسخ إلى الحافظة!" // "Copied to Clipboard!"
                    visible: false
                    delay: 0
                    timeout: 2000
                    y: -40 // Shows above the button
                    parent: saveBtn
                    
                    contentItem: Text {
                        text: copyToolTip.text
                        color: "white"
                        font.pixelSize: 14
                    }

                    background: Rectangle {
                        color: "#34495E"
                        radius: 8
                    }
                    
                }

                Timer {
                    id: copyTimer
                    interval: 2000
                    onTriggered: copyToolTip.visible = false
                }
            }
        }

        
    }
}