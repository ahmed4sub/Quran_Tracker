import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15


Rectangle {
    id: root
    width: memberListView.view.width
    //width:memberListView.width
    height: 80 // Increased height for better spacing
    color: "white"
    radius: 20
    border.color: "#F0EDE7"


    property string memberId: ""
    property string memberName: ""
    property string memberPhone: ""
    property string memberJuz: ""
    property string memberGroup: ""

    //property string gender: ""
    //property string joined: ""
    //property var onEndSession: () => {}

    //property bool hovered: false
    //property bool selected: false



    RowLayout {
        anchors.fill: parent
        anchors.rightMargin: 10
        anchors.leftMargin: 20
        layoutDirection: Qt.RightToLeft
        spacing: 20

        // 1. The Dark Green Juz Badge
        Rectangle {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 60
            color: "#0B6E4F" 
            radius: 15
            
            Text {
                anchors.centerIn: parent
                text: memberId
                color: "white"
                font.bold: true
                font.pixelSize: 20
            }
        }

        // name
        Label { 
            text: root.memberName
            font.pixelSize: 18
            color: "#374151"
            Layout.preferredWidth: 300
            Layout.alignment: Qt.AlignVCenter
            //horizontalAlignment: Qt.AlignLeft
        }

        // phone
        Label { 
            text: root.memberPhone
            font.pixelSize: 18
            color: "#374151"
            Layout.preferredWidth: 100
            Layout.alignment: Qt.AlignVCenter
        }


        //Item { Layout.fillWidth: true }

        // Client group number
        Label { 
            text: "Group: " + root.memberGroup
            font.pixelSize: 16
            color: "#2D3436"
            font.weight: Font.Medium
            Layout.preferredWidth: 150
            Layout.alignment: Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            spacing :10

            // Edit Button
            Button {
                Layout.preferredWidth : 70
                Layout.preferredHeight: 30
                text: "Edit"
                font.pixelSize: 13
                font.bold: true
                font.family: "Monospace"
                
                background: Rectangle {
                    color: parent.pressed ? "#ece7e0" : parent.hovered ? "#f6f2ed" : "#4b5563"
                    radius: 5
                }
                
                contentItem: Text {
                    text: parent.text
                    color: "#facc21"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: parent.font
                }

                onClicked: {
                    editMemberPopup.editingId = root.memberId
                    editMemberPopup.nameValue = root.memberName
                    editMemberPopup.phoneValue = root.memberPhone
                    editMemberPopup.groupValue = root.memberGroup
                    editMemberPopup.open()
                }
            }

            // Delete Button
            Button {
                Layout.preferredWidth : 70
                Layout.preferredHeight: 30
                text: "Disable"
                font.pixelSize: 13
                font.bold: true
                font.family: "Monospace"
                
                background: Rectangle {
                    color: parent.pressed ? "#ece7e0" : parent.hovered ? "#f6f2ed" : "#4b5563"
                    radius: 5
                }
                
                contentItem: Text {
                    text: parent.text
                    color: "#f85b4c"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: parent.font
                }

                onClicked: {
                    // Assuming your model has an 'id' property
                    backend.delete_member(root.memberId) 
                }
            }

        }

    }
}