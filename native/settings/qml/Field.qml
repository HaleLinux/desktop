import QtQuick
import org.kde.kirigami as Kirigami

Kirigami.SearchField {
    id: field

    required property var window
    required property var results // the List that shows them

    placeholderText: window.say("Ayar ara", "Search settings")
    Accessible.name: placeholderText
    text: window.words
    autoAccept: false
    focusSequences: [] // the window has it, for the time when the page has the keyboard
    onTextEdited: window.words = text
    onAccepted: results.openFirst()
    Connections {
        target: field.window
        function onWordsChanged() { if (field.text !== field.window.words) field.text = field.window.words; }
    }
    Keys.onEscapePressed: window.words = ""
    Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
}
