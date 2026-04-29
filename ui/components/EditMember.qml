import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Popup {
    id: editMemberPopup
    anchors.centerIn: Overlay.overlay
    width: 450
    height: 550
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    // --- Data Properties ---
    // These are filled when you open the popup from the list
    property int editingId: -1
    property alias nameValue: nameInput.text
    property alias phoneValue: phoneInput.text
    property alias groupValue: groupInput.text

    // --- Background ---
    background: Rectangle {
        radius: 20
        color: "#FCFAF7"
        border.color: "#E0DCD5"
        border.width: 1
        
        // Simple shadow effect
        layer.enabled: true
    }

    onClosed: {
        errorMsg.visible = false
    }

    contentItem: ColumnLayout {
        anchors.fill: parent
        anchors.margins: 25
        spacing: 15
        layoutDirection: Qt.RightToLeft

        // --- Header Section ---
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 60

            Column {
                anchors.right: parent.right
                spacing: 5
                Text {
                    text: "تعديل بيانات العضو"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#2D3436"
                }
                Text {
                    text: "تحديث معلومات العضو في النظام"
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
                    onClicked: editMemberPopup.close()
                }
            }
        }

        // --- Input Fields ---
        // Name
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5
            Text { text: "الاسم *"; font.bold: true; Layout.alignment: Qt.AlignRight }
            TextField {
                id: nameInput
                placeholderText: "اسم العضو"
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                rightPadding: 15
                background: Rectangle {
                    implicitHeight: 45
                    radius: 10
                    border.color: nameInput.activeFocus ? "#0B6E4F" : "#E0DCD5"
                }
            }
        }

        // Phone
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5
            Text { text: "رقم الهاتف"; font.bold: true; Layout.alignment: Qt.AlignRight }
            TextField {
                id: phoneInput
                placeholderText: "+249..."
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                rightPadding: 15
                background: Rectangle {
                    implicitHeight: 45
                    radius: 10
                    border.color: phoneInput.activeFocus ? "#0B6E4F" : "#E0DCD5"
                }
            }
        }

        // Group
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5
            Text { text: "رقم المجموعة (1-30)"; font.bold: true; Layout.alignment: Qt.AlignRight }
            TextField {
                id: groupInput
                placeholderText: "رقم بين 1 و 30"
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                rightPadding: 15
                validator: IntValidator { bottom: 1; top: 30 }
                background: Rectangle {
                    implicitHeight: 45
                    radius: 10
                    border.color: groupInput.activeFocus ? "#0B6E4F" : "#E0DCD5"
                }
            }
        }

        // --- Error Message ---
        Text {
            id: errorMsg
            text: "هذا الرقم مسجل لعضو آخر بالفعل!"
            color: "#E74C3C"
            visible: false
            font.pixelSize: 12
            Layout.alignment: Qt.AlignHCenter
        }

        Item { Layout.fillHeight: true } // Spacer

        // --- Action Buttons ---
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // Update Button
            Button {
                id: updateBtn
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                
                contentItem: Text {
                    text: "حفظ التعديلات"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: updateBtn.pressed ? "#084D37" : "#0B6E4F"
                    radius: 12
                }
                
                onClicked: {
                    var groupId = parseInt(groupInput.text)
                    
                    // This will now always succeed
                    backend.edit_member(editMemberPopup.editingId, nameInput.text, phoneInput.text, groupId)
                    
                    errorMsg.visible = false
                    editMemberPopup.close()
                }
            }
        }
    }
}