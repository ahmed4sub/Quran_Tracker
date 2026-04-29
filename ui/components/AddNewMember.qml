import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15


Popup {
    id: addMemberPopup
    anchors.centerIn: Overlay.overlay
    width: 450
    height: 550
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    // --- Background with Shadow ---
    background: Rectangle {
        radius: 20
        color: "#FCFAF7" // Off-white/Creamy background from screenshot
        
        
    }

    contentItem: ColumnLayout {
        anchors.fill: parent
        anchors.margins: 25
        spacing: 20
        layoutDirection: Qt.RightToLeft

        // --- Header Section ---
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 60

            Column {
                anchors.right: parent.right
                spacing: 5
                Text {
                    text: "إضافة عضو جديد"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#2D3436"
                }
                Text {
                    text: "أدخل بيانات العضو الجديد"
                    font.pixelSize: 14
                    color: "#95A5A6"
                }
            }

            // Close Button (X)
            Text {
                text: "✕"
                font.pixelSize: 20
                color: "#7F8C8D"
                anchors.left: parent.left
                anchors.top: parent.top
                
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: addMemberPopup.close()
                }
            }
        }

        // --- Input: Name ---
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Text {
                text: "الاسم *"
                font.pixelSize: 14
                font.bold: true
                Layout.alignment: Qt.AlignRight
            }
            TextField {
                id: nameInput
                placeholderText: "اسم العضو"
                font.pixelSize: 14
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                rightPadding: 15
                background: Rectangle {
                    implicitHeight: 50
                    radius: 12
                    border.width: nameInput.activeFocus ? 2 : 1
                    border.color: nameInput.activeFocus ? "#0B6E4F" : "#E0DCD5"
                    color: "white"
                }
            }
        }

        // --- Input: Phone ---
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Text {
                text: "رقم الهاتف"
                font.pixelSize: 14
                font.bold: true
                Layout.alignment: Qt.AlignRight
            }
            TextField {
                id: phoneInput
                placeholderText: "+249900008117"
                font.pixelSize: 14
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                rightPadding: 15
                background: Rectangle {
                    implicitHeight: 50
                    radius: 12
                    border.width: phoneInput.activeFocus ? 2 : 1
                    border.color: phoneInput.activeFocus ? "#0B6E4F" : "#E0DCD5"
                    color: "white"
                }
            }
        }

        ///group
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Text {
                text: "رقم المجموعة"
                font.pixelSize: 14
                font.bold: true
                Layout.alignment: Qt.AlignRight
            }
            TextField {
                id: groupInput
                placeholderText: "1,2,3 ..."
                font.pixelSize: 14
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                rightPadding: 15
                validator: IntValidator { bottom: 1; top: 30 }
                background: Rectangle {
                    implicitHeight: 50
                    radius: 12
                    border.width: groupInput.activeFocus ? 2 : 1
                    border.color: groupInput.activeFocus ? "#0B6E4F" : "#E0DCD5"
                    color: "white"
                }
            }
        }

        // --- Input: Juz (Dropdown) ---
        /*ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Text {
                text: "الجزء*"
                font.pixelSize: 14
                font.bold: true
                Layout.alignment: Qt.AlignRight
            }
            
            // Reusing your customized ComboBox logic here
            ComboBox {
                id: juzSelect
                Layout.fillWidth: true
                model: ["جزء 1", "جزء 2", "جزء 3"] // Add more as needed
                currentIndex: 0
                
                contentItem: Text {
                    text: juzSelect.displayText
                    font.pixelSize: 15
                    color: "#2D3436"
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignRight
                    rightPadding: 15
                }

                background: Rectangle {
                    implicitHeight: 50
                    radius: 12
                    border.color: "#E0DCD5"
                    color: "#F8F7F4"
                }
                
                indicator: Text {
                    text: "⌄"
                    font.pixelSize: 20
                    color: "#A0A0A0"
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }*/

        Item { Layout.fillHeight: true } // Spacer

        // --- Action Button ---
        Button {
            id: saveBtn
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            
            contentItem: Text {
                text: "إضافة"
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
                var group_number = parseInt(groupInput.text, 10)
                backend.add_new_member(nameInput.text, phoneInput.text, group_number)
                console.log("Adding Member:", nameInput.text, phoneInput.text)
                addMemberPopup.close()
            }
        }
    }
}