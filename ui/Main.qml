import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import "components" as Components


ApplicationWindow {
    visible: true
    visibility:"Maximized"
    width: 1200
    height: 800
    title: "متابعة ختمة القرآن"
    //color: "#F9F6F1" // Creamy background from screenshot
    color :"#ece7e0"

    // CRITICAL: Set layout direction to Right-to-Left for Arabic
    
    //memberListView.model : backend.clients // Directly use the updated clients property

    // --- Color Palette ---
    property color colorPrimary: "#1E513E"   // Dark Green Header
    property color colorAccent: "#2E7D61"    // Lighter Green
    property color colorTextWhite: "#FFFFFF"
    property color colorTextDark: "#333333"
    property color colorCardBg: "#FFFFFF"
    property color colorDanger: "#D9534F"    // Red for 'Remaining'
    property color colorSuccess: "#5CB85C"   // Green for 'Completed'
    property color colorCreamy: "#F9F6F1"   // creamy


    property string currentSection: "reading_managment" // waypoints, flightplan, settings


    // Place this inside your root ApplicationWindow or Item
    Rectangle {
        id: overlay
        anchors.fill: parent
        color: "#000000"
        opacity: 0 // Hidden by default
        visible: opacity > 0
        z: 100 // Ensure it's above everything else

        // Smooth transition for the dimming effect
        Behavior on opacity {
            NumberAnimation { duration: 250 }
        }

        // Capture clicks to prevent interacting with the background
        MouseArea {
            anchors.fill: parent
            enabled: overlay.visible
        }
    }

    // --- Main Layout ---
    ColumnLayout {
        anchors.fill: parent
        //anchors.margins: 20
        anchors.rightMargin : 150
        anchors.leftMargin : 150
        anchors.topMargin : 50
        spacing: 15
        layoutDirection : Qt.RightToLeft

        // ==========================
        // 1. TOP HEADER (Green Card)
        // ==========================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 250
            radius: 15
            color: colorPrimary

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 15
                layoutDirection : Qt.RightToLeft

                // Title Section
                Text {
                    text: "📖 🕋 بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ 📖" 
                    color: "white"
                    font.pixelSize: 18
                    Layout.alignment: Qt.AlignHCenter
                }
                
                Text {
                    //text: " متابعة ختمة القرآن الكريم" 
                    text: "متابعة ختمة القرآن الكريم (" + backend.currentKhatma + ")"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 28
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    //text: "٢٩ شعبان ١٤٤٧ هـ  •  ١٧ فبراير ٢٠٢٦"
                    text: backend.hijriDate + " هـ  •  " + backend.gregorianDate
                    color: "#E0E0E0"
                    font.pixelSize: 14
                    Layout.alignment: Qt.AlignHCenter
                }
// Stats Pills (Remaining / Completed)
                
            }
        }

        // ==========================
        // 2. TABS & ACTIONS
        // ==========================
        
        // Tabs
        // Tab Bar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 70
            //height : parent.height
            //Layout.fillHeight: true
            //color: "transparent"
            //color : "white"
            color:colorCardBg
            radius: 15
            //border:true
            //border.width :1
            
            

            RowLayout {
                anchors.fill:parent
                anchors.margins:10
                layoutDirection : Qt.RightToLeft
                //Layout.fillWidth: true
                //Layout.fillHeight : true
                //anchors.centerIn:parent
                //height :50
                spacing: 10
                
                // Flight Plan Tab
                Button {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: "متابعة القراءة"
                    font.pixelSize: 18
                    font.bold: true
                    //font.family: "Monospace"
                    
                    background: Rectangle {
                        color: currentSection === "reading_managment" ? "#2E7D61" : colorCreamy
                        radius: 15
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        color: currentSection === "reading_managment" ? "#ffffff" : "black"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font: parent.font
                    }
                    
                    onClicked: currentSection = "reading_managment"
                }
                
                // Settings Tab
                Button {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: "إدارة الأعضاء"
                    font.pixelSize: 18
                    font.bold: true
                    //font.family: "Monospace"
                    
                    background: Rectangle {
                        color: currentSection === "members_managment" ? "#2E7D61" : colorCreamy
                        radius: 15
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        color: currentSection === "members_managment" ? "#ffffff" : "black"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font: parent.font
                    }
                    
                    onClicked: currentSection = "members_managment"
                }
            }

            
        }
        /*RowLayout {
            Layout.fillWidth: true
            spacing: 0
            
            // Tab 1: Reading Tracking (Active)
            Rectangle {
                Layout.fillWidth: true; height: 45
                color: "white"
                radius: 10
                border.width: 1; border.color: "#E0E0E0"
                
                Text { 
                    anchors.centerIn: parent; 
                    text: "📖 متابعة القراءة"; 
                    font.bold: true; color: colorPrimary 
                }
            }

            // Tab 2: Member Management (Inactive)
            Rectangle {
                Layout.fillWidth: true; height: 45
                color: "#F0F0F0"
                radius: 10
                opacity: 0.7
                
                Text { 
                    anchors.centerIn: parent; 
                    text: "👥 إدارة الأعضاء"; 
                    color: "#888" 
                }
            }
        }*/

        Flickable {
            //anchors.fill: parent
            Layout.fillWidth: true
            Layout.fillHeight: true
            //width:parent.width
            contentHeight: readingContent.height
            clip: true
            visible: currentSection === "reading_managment"
            
            ColumnLayout {
                id: readingContent
                anchors.left: parent.left
                anchors.right: parent.right
                Layout.fillWidth: true
                layoutDirection : Qt.RightToLeft
                //width: parent.width
                spacing: 0
                

                // Action Buttons
                RowLayout {
                    //Layout.alignment: Qt.AlignHCenter
                    layoutDirection : Qt.RightToLeft
                    Layout.fillWidth: true
                    spacing: 15
                    
                    Button {
                        text: "📄 إنشاء الرسالة اليومية"
                        Layout.preferredHeight : 50
                        Layout.preferredWidth : 210
                        contentItem: Text {
                            text: parent.text
                            color: colorTextDark
                            font.bold: true
                            font.pixelSize: 16
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: parent.hovered? colorCreamy : colorCardBg
                            //color: parent.down ? colorAccent : (parent.hovered ? colorCreamy : colorCardBg)
                            radius: 8
                            border.color: "#CCC"
                            
                        }

                        onClicked : {
                            messegePopup.reportText = backend.generate_whatsapp_report()
                            messegePopup.open()
                        }
                    }

                    Button {
                        text: "🔄 إعادة تعيين"
                        Layout.preferredHeight : 50
                        Layout.preferredWidth : 210
                        hoverEnabled: true
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 16
                            font.bold: true
                            color: colorTextDark
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            
                            color: parent.hovered? colorCreamy : colorCardBg
                            //color: parent.down ? colorAccent : (parent.hovered ? colorCreamy : colorCardBg)

                            border.color: "#CCC"
                            radius: 8
                        }
                        onClicked: resetConfirmation.open()
                    }
                }

                Item{height : 10}

                // ==========================
                // 3. JUZ TRACKING LIST
                // ==========================
                
                Text {
                    text: "📖 متابعة الأجزاء"
                    color: colorPrimary
                    font.bold: true
                    font.pixelSize: 18
                    Layout.topMargin: 10
                }

                Rectangle{
                    Layout.fillWidth:true
                    height : 2
                    color :"#beb4a2"
                }
                Item{height : 10}


                ///list view for content /chech reading clint and managment
                ListView {
                    id: juzListView
                    Layout.fillWidth: true
                    //Layout.fillHeight: true
                    height: contentHeight
                    model: backend.juzSummaryList // Use the dynamic backend property
                    spacing: 12
                    clip: true

                    delegate: Rectangle {
                        width: juzListView.width
                        height: 80
                        color: "white"
                        radius: 20
                        border.color: "#F0EDE7"

                        RowLayout {
                            anchors.fill: parent
                            anchors.rightMargin: 10
                            anchors.leftMargin: 20
                            layoutDirection: Qt.RightToLeft
                            spacing: 15

                            // 1. Juz Badge
                            Rectangle {
                                Layout.preferredWidth: 60
                                Layout.preferredHeight: 60
                                color: "#0B6E4F"
                                radius: 15
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.juz
                                    color: "white"
                                    font.bold: true
                                    font.pixelSize: 20
                                }
                            }

                            // 2. Members Row
                            Row {
                                Layout.fillWidth: true
                                layoutDirection: Qt.RightToLeft
                                spacing: 10

                                Repeater {
                                    // Access the list of member objects we created in Python
                                    model: modelData.member_objects 

                                    CheckBox {
                                        id: control
                                        text: modelData.name
                                        
                                        // Set initial state from database (1 = checked)
                                        checked: modelData.status === 1 

                                        contentItem: Rectangle {
                                            implicitWidth: textLabel.implicitWidth + 45
                                            implicitHeight: 42
                                            radius: 21
                                            color: control.checked ? "#E9FFF7" : "#F2EFE9"
                                            border.color: control.checked ? "#1DB980" : "#E0DCD5"

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 8
                                                layoutDirection: Qt.RightToLeft

                                                // Checkbox Indicator
                                                Rectangle {
                                                    width: 18; height: 18; radius: 4
                                                    border.color: control.checked ? "#1DB980" : "#A0A0A0"
                                                    color: "white"
                                                    Rectangle {
                                                        width: 10; height: 10; radius: 2
                                                        anchors.centerIn: parent
                                                        color: "#1DB980"
                                                        visible: control.checked
                                                    }
                                                }

                                                Text {
                                                    id: textLabel
                                                    text: control.text
                                                    font.bold: true
                                                    font.pixelSize: 15
                                                    color: control.checked ? "#0B6E4F" : "#2D3436"
                                                }
                                            }
                                        }

                                        indicator: Item {} // Hide default indicator

                                        // SAVE PROGRESS TO DATABASE
                                        onToggled: {
                                            backend.toggle_progress(modelData.member_id, parseInt(modelData.juz), checked)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                /*ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    height:contentHeight
                    interactive: false
                    clip: true
                    spacing: 12

                    model: ListModel {
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "02"; members: "ناصر,فهد,علي,عمر,سعد" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "02"; members: "ناصر,فهد,علي,عمر,سعد" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }
                        ListElement { juz: "01"; members: " يأحمد شمس الدين,محمد عبد الله,عبدالله عياس,خالد مينستي,ييابت يوسف" }

                        // ... more elements
                    }

                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 80 // Increased height for better spacing
                        color: "white"
                        radius: 20
                        border.color: "#F0EDE7"
                        
                        // Use a ButtonGroup to ensure only one selection per Row
                        //ButtonGroup { id: memberGroup }

                        RowLayout {
                            anchors.fill: parent
                            anchors.rightMargin: 10
                            anchors.leftMargin: 20
                            layoutDirection: Qt.RightToLeft
                            spacing: 15

                            // 1. The Dark Green Juz Badge
                            Rectangle {
                                Layout.preferredWidth: 60
                                Layout.preferredHeight: 60
                                color: "#0B6E4F" 
                                radius: 15
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: model.juz
                                    color: "white"
                                    font.bold: true
                                    font.pixelSize: 20
                                }
                            }

                            // 2. Members List
                            // Members List (Multi-Select version)
                            Row {
                                Layout.fillWidth: true
                                layoutDirection: Qt.RightToLeft
                                spacing: 10
                                
                                Repeater {
                                    model: members.split(",")
                                    
                                    CheckBox {
                                        id: control
                                        text: modelData
                                        
                                        // Custom Multi-Select Pill Styling
                                        contentItem: Rectangle {
                                            implicitWidth: textLabel.implicitWidth + 45
                                            implicitHeight: 42
                                            radius: 21
                                            // Color changes based on whether this specific name is checked
                                            color: control.checked ? "#E9FFF7" : "#F2EFE9"
                                            border.color: control.checked ? "#1DB980" : "#E0DCD5"
                                            border.width: 1

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 8
                                                layoutDirection: Qt.RightToLeft

                                                // The Indicator Circle (Checkbox style)
                                                Rectangle {
                                                    width: 18; height: 18; radius: 4 // Square with slight radius for checkbox look
                                                    border.color: control.checked ? "#1DB980" : "#A0A0A0"
                                                    color: "white"
                                                    anchors.verticalCenter: parent.verticalCenter

                                                    // Checkmark icon or simple fill
                                                    Rectangle {
                                                        width: 10; height: 10; radius: 2
                                                        anchors.centerIn: parent
                                                        color: "#1DB980"
                                                        visible: control.checked
                                                    }
                                                }

                                                Text {
                                                    id: textLabel
                                                    text: control.text
                                                    font.bold: true
                                                    font.pixelSize: 15
                                                    color: control.checked ? "#0B6E4F" : "#2D3436"
                                                    verticalAlignment: Text.AlignVCenter
                                                }
                                            }
                                        }
                                        
                                        // Disable default CheckBox indicator
                                        indicator: Item {} 
                                        
                                        // LOGIC: Print to console when a name is selected/unselected
                                        onCheckedChanged: {
                                            console.log("Juz " + model.juz + ": " + text + " is now " + (checked ? "Selected" : "Unselected"))
                                        }
                                    }
                                }
                            }
                        }
                    }
                }*/
            }    
        }


        ///member managment
        Flickable {
            //anchors.fill: parent
            Layout.fillWidth: true
            Layout.fillHeight: true
            //width:parent.width
            contentHeight: memberArea.height
            clip: true
            visible: currentSection === "members_managment"
            
            ColumnLayout {
                id: memberArea
                anchors.left: parent.left
                anchors.right: parent.right
                Layout.fillWidth: true
                layoutDirection : Qt.RightToLeft
                //width: parent.width
                spacing: 5
                

                // Add member Buttons
                Button {
                    text: "إضافة عضو ➕"
                    Layout.preferredHeight : 50
                    Layout.preferredWidth : 210
                    hoverEnabled: true
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 16
                        font.bold: true
                        color: colorTextDark
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        
                        color: parent.hovered? colorCreamy : colorCardBg
                        //color: parent.down ? colorAccent : (parent.hovered ? colorCreamy : colorCardBg)

                        border.color: "#CCC"
                        radius: 8
                    }
                    onClicked: newMemberPopup.open()
                }

                Item{height : 8}

                /*Item{height : 8}

                Rectangle{
                    Layout.fillWidth:true
                    height : 2
                    color :"#beb4a2"
                }

                Item{height : 8}*/


                ///////
                // --- 2. Search and Filter Bar ---
                /*RowLayout {
                    Layout.fillWidth: true
                    spacing: 15
                    layoutDirection: Qt.RightToLeft

                    // Search Input
                    Rectangle {
                        Layout.fillWidth: true
                        height: 45
                        color: "#F8F7F4"
                        radius: 10
                        border.color: "#E0DCD5"

                        TextField {
                            anchors.fill: parent
                            placeholderText: "البحث بالاسم أو الهاتف..."
                            horizontalAlignment: Text.AlignRight
                            rightPadding: 40
                            font.pixelSize: 16
                            //background: Item {} // Remove default border
                            background: Rectangle {
                                radius: 12
                                //color: parent.focus ? colorPrimary : "#F9FAFB"
                                border.width: parent.focus ? 2 : 1
                                border.color: parent.focus ? colorPrimary : "#E5E7EB"


                            }
                        }
                        Text {
                            text: "🔍"
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // Filter Dropdown (Simplified)
                    ComboBox {
                        id: juzDropdown
                        implicitWidth: 150
                        implicitHeight: 45
                        
                        // 1. The Data Model
                        model: ["كل الأجزاء", "جزء 1", "جزء 2", "جزء 3", "جزء 4", "جزء 5",
                                "جزء 6", "جزء 7", "جزء 8", "جزء 9", "جزء 10" , "جزء 11" , "جزء 12",
                                "جزء 13", "جز14 2", "جزء 15", "جزء 16", "جزء 17" , "جزء 18" , "جزء 19",
                                "جزء 20", "جزء 21", "جزء 22", "جزء 23", "جزء 24" , "جزء 25" , "جزء 26",
                                "جزء 27", "جزء 28", "جزء 29", "جزء 30"] // Add up to 30
                        
                        // Right-to-Left support
                        //layoutDirection: Qt.RightToLeft

                        // --- Custom Styling ---

                        // The Main Button (Collapsed State)
                        delegate: ItemDelegate {
                            id: itemDelegate
                            width: juzDropdown.width
                            padding: 10
                            //layoutDirection: Qt.RightToLeft

                            contentItem: RowLayout {
                                spacing: 10
                                layoutDirection: Qt.RightToLeft
                                
                                // Checkmark (Only visible if selected)
                                Text {
                                    text: "✓"
                                    font.pixelSize: 14
                                    color: "#2D3436"
                                    visible: juzDropdown.currentIndex === index
                                    Layout.preferredWidth: 20
                                }

                                Text {
                                    text: modelData
                                    color: itemDelegate.visualFocus || itemDelegate.hovered ? "white" : "#2D3436"
                                    font.pixelSize: 16
                                    elide: Text.ElideRight
                                    verticalAlignment: Text.AlignVCenter
                                    Layout.fillWidth: true
                                }
                            }

                            background: Rectangle {
                                // This creates the orange rounded highlight from your screenshot
                                color: itemDelegate.visualFocus || itemDelegate.hovered ? "#F1B122" : "transparent"
                                radius: 8
                                anchors.fill: parent
                                anchors.margins: 4
                            }
                        }

                        // The Text shown on the button when closed
                        contentItem: Text {
                            rightPadding: 35
                            text: juzDropdown.displayText
                            font.pixelSize: 16
                            color: "#2D3436"
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignRight
                        }

                        // The Down Arrow
                        indicator: Text {
                            text: "⌄"
                            font.pixelSize: 18
                            color: "#A0A0A0"
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        // The Button Background
                        background: Rectangle {
                            implicitWidth: 120
                            implicitHeight: 45
                            color: "#F8F7F4"
                            border.color: "#E0DCD5"
                            radius: 10
                        }

                        // 2. The Popup Menu (The list that opens)
                        popup: Popup {
                            y: juzDropdown.height + 5
                            width: juzDropdown.width + 50 // Slightly wider like in your screenshot
                            implicitHeight: contentItem.implicitHeight > 300 ? 300 : contentItem.implicitHeight
                            padding: 5

                            contentItem: ListView {
                                clip: true
                                implicitHeight: contentHeight
                                model: juzDropdown.delegateModel
                                currentIndex: juzDropdown.highlightedIndex
                                
                                // Scrollbar styling
                                ScrollIndicator.vertical: ScrollIndicator { }
                            }

                            background: Rectangle {
                                color: "white"
                                border.color: "#E0DCD5"
                                radius: 12
                                
                                // Adding a soft shadow effect
                                layer.enabled: true
                                layer.effect: Qt.createQmlObject("import Qt5Compat.GraphicalEffects; DropShadow { blur: 15; color: '#20000000'; verticalOffset: 5 }", parent)
                            }
                        }
                    }
                }*/

                Item{height : 15}

            
                // --- 3. Member List ---
                ListView {
                    id: memberListView
                    Layout.fillWidth: true
                    height: contentHeight // Unrolls list for the Flickable
                    interactive: false
                    spacing: 10
                    //model: 10 // Example: replace with your actual member model

                    //model: memberModel
                    //model: backend ? backend.get_clients() : []
                    model: backend.clients

                    delegate: Components.MemberRaw {
                        width: memberListView.width

                        memberId: modelData.id
                        memberName: modelData.name
                        memberPhone: modelData.phone
                        memberGroup: modelData.group_id
                    }

                    /*delegate: Rectangle {
                        width: memberListView.width
                        height: 70
                        color: "white"
                        radius: 12
                        border.color: "#F0EDE7"

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            layoutDirection: Qt.RightToLeft

                            // Member Info
                            ColumnLayout {
                                spacing: 4
                                Text {
                                    text: "أحمد محمد" // Replace with model.name
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#2D3436"
                                }
                                Text {
                                    text: "جزء 01" // Replace with model.juz
                                    font.pixelSize: 13
                                    color: "#0B6E4F"
                                }
                            }

                            Item { Layout.fillWidth: true } // Spacer

                            // Action Buttons (Edit / Delete)
                            Row {
                                spacing: 15
                                
                                // Edit Button
                                Text {
                                    text: "✏️"
                                    font.pixelSize: 18
                                    MouseArea { anchors.fill: parent; onClicked: console.log("Edit") }
                                }
                                
                                // Delete Button
                                Text {
                                    text: "🗑️"
                                    font.pixelSize: 18
                                    color: "#D63031"
                                    MouseArea { anchors.fill: parent; onClicked: console.log("Delete") }
                                }
                            }
                        }
                    }*/
                }

                


                
            }    
        }
        
        

        

        /*ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 10

            // The Data Model
            model: ListModel {
                ListElement { juz: "جزء 01"; members: "يوسف,خالد,عبدالله,محمد,أحمد" }
                ListElement { juz: "جزء 02"; members: "ناصر,فهد,علي,عمر,سعد" }
                ListElement { juz: "جزء 03"; members: "ماجد,عبدالرحمن,سلطان,إبراهيم,ياسر" }
                ListElement { juz: "جزء 04"; members: "حسان,عثمان,أنس,بلال,حمزة" }
                // Add more rows here...
            }

            // The Row Delegate
            delegate: Rectangle {
                width: ListView.view.width
                height: 60
                color: "white"
                radius: 10
                border.color: "#EEE"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 15
                    anchors.rightMargin: 15
                    layoutDirection : Qt.RightToLeft
                    
                    // Juz Number Label
                    Text {
                        text: model.juz
                        color: colorPrimary
                        font.bold: true
                        font.pixelSize: 16
                        Layout.preferredWidth: 80
                    }

                    // Divider
                    Rectangle { width: 1; height: 30; color: "#EEE" }

                    // Members List (Horizontal Radio Buttons)
                    Row {
                        spacing: 20
                        Layout.fillWidth: true
                        layoutDirection : Qt.RightToLeft
                        
                        // We parse the CSV string of names to create buttons dynamically
                        Repeater {
                            model: members.split(",")
                            
                            RadioButton {
                                text: modelData
                                
                                //layoutDirection : Qt.RightToLeft
                                
                                contentItem: Text {
                                    text: parent.text
                                    font.pixelSize: 14
                                    color: parent.checked ? colorPrimary : "#666"
                                    leftPadding: parent.indicator.width + 5
                                    verticalAlignment: Text.AlignVCenter
                                }
                                
                                // Custom coloring for the radio circle
                                indicator: Rectangle {
                                    implicitWidth: 18
                                    implicitHeight: 18
                                    radius: 9
                                    border.color: parent.checked ? colorPrimary : "#bbb"
                                    
                                    Rectangle {
                                        visible: parent.parent.checked
                                        width: 10
                                        height: 10
                                        radius: 5
                                        color: colorPrimary
                                        anchors.centerIn: parent
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }*/
    }

    Components.AddNewMember {
        id: newMemberPopup
    }

    Components.EditMember {
        id: editMemberPopup
    }

    Components.WmessegePopup {
        id: messegePopup
    }

    Components.MemberRaw {
        id: memberRaw
    }

    // Add this Dialog to your main QML file
    Popup {
        id: resetConfirmation
        anchors.centerIn: parent
        width: 340
        height: 200
        modal: true
        focus: true
        closePolicy: Popup.NoAutoClose
        z: 101

        // Logic to trigger the background dimming
        onOpened: overlay.opacity = 0.5
        onClosed: overlay.opacity = 0

        background: Rectangle {
            color: "white"
            radius: 15
            border.color: "#ecf0f1"
            
            // Shadow effect
            layer.enabled: true
            layer.effect: Qt.createQmlObject("import Qt5Compat.GraphicalEffects; DropShadow { blur: 15; color: '#20000000'; verticalOffset: 5 }", parent)
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Text {
                text: "تأكيد المسح"
                font.pixelSize: 20
                font.bold: true
                color: "#2c3e50"
                Layout.alignment: Qt.AlignRight
            }

            Text {
                text: "هل أنت متأكد من مسح جميع تبليغات اليوم؟\nلا يمكن التراجع عن هذا الإجراء."
                font.pixelSize: 16
                color: "#7f8c8d"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
            }

            Item { Layout.fillHeight: true } // Spacer

            RowLayout {
                spacing: 10
                Layout.fillWidth: true

                // Cancel Button
                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    onClicked: resetConfirmation.close()
                    
                    contentItem: Text { text: "إلغاء"; color: "#95a5a6"; horizontalAlignment: Text.AlignHCenter ;verticalAlignment: Text.AlignVCenter; font.pixelSize: 16}
                    background: Rectangle { color: "transparent"; border.color: "#bdc3c7"; radius: 8 }
                }

                // Confirm Button (The Danger Action)
                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    onClicked: {
                        backend.reset_today_progress()
                        resetConfirmation.close()
                    }

                    contentItem: Text { text: "مسح"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter ;verticalAlignment: Text.AlignVCenter; font.pixelSize: 16}
                    background: Rectangle { color: "#e74c3c"; radius: 8 }
                }
            }
        }
    }
}