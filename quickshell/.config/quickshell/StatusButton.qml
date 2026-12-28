import QtQuick
import QtQuick.Controls

Button {
    id: button
    required property Appearance theme
    required property string glyph
    required property bool indicatorActive

    implicitWidth: 24
    implicitHeight: 26
    hoverEnabled: true
    ToolTip.visible: hovered && !highlighted
    ToolTip.delay: 500
    ToolTip.text: Accessible.name

    contentItem: Text {
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 17
        text: button.glyph
        color: button.hovered || button.highlighted ? button.theme.accent
            : button.indicatorActive ? button.theme.foreground : button.theme.muted
    }

    background: Rectangle {
        radius: 5
        color: "transparent"
        border.color: button.visualFocus ? button.theme.accent : "transparent"
    }
}
