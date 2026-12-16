/*
 * File: ModuleCard.qml
 *
 * Description:
 * Framed container used by every block of the popout: a header with
 * icon, title and optional trailing text, followed by free content.
 * Inside ModuleGrid (`managed`) it also offers the ⋮ menu, drag and resize.
 *
 * Responsibilities:
 * - Give all popout modules the same frame, padding and header.
 * - Report what the user wants to do with the card; the grid applies it.
 *
 * Signals:
 * - moveRequested(step), sizeRequested(changes), hideRequested, configureRequested
 * - dragStarted / dragMoved(scenePoint), dragFinished(commit)
 * - resizeStarted / resizeMoved(scenePoint), resizeFinished(commit)
 *
 * Dependencies:
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"

Rectangle {
    id: root

    // ── API pública ─────────────────────────────────────────────────
    property string title: ""
    property string iconName: ""
    property string trailingText: ""
    property color accentColor: Theme.primary
    default property alias content: body.data

    // ── Lo fija ModuleGrid ──────────────────────────────────────────
    property bool managed: false       // dentro del grid: hay menú ⋮
    property bool editMode: false      // se puede arrastrar y redimensionar
    property bool configurable: false
    property bool lifted: false        // se está arrastrando o redimensionando
    property real fixedHeight: 0       // 0 = alto del contenido
    property int span: 2               // columnas que ocupa
    property int rows: 0               // filas fijas, 0 = automático
    property bool menuOpen: false

    signal moveRequested(int step)
    signal sizeRequested(var changes)
    signal hideRequested
    signal configureRequested
    signal dragStarted(point scenePoint)
    signal dragMoved(point scenePoint)
    signal dragFinished(bool commit)
    signal resizeStarted(point scenePoint)
    signal resizeMoved(point scenePoint)
    signal resizeFinished(bool commit)

    implicitHeight: fixedHeight > 0 ? fixedHeight : head.height + body.implicitHeight + Theme.spacingM * 2 + Theme.spacingS
    radius: Theme.cornerRadius
    color: Theme.surfaceContainerHigh
    border.width: lifted ? 2 : 1
    border.color: lifted || editMode ? Theme.primary : Theme.outline

    Accessible.role: Accessible.Grouping
    Accessible.name: title

    Column {
        id: head
        x: Theme.spacingM
        y: Theme.spacingM
        width: root.width - Theme.spacingM * 2
        spacing: Theme.spacingS

        Item {
            width: parent.width
            height: Math.max(header.implicitHeight, root.managed ? menuButton.height : 0)

            // Asa de arrastre: toda la cabecera, solo al editar
            MouseArea {
                anchors.fill: parent
                enabled: root.editMode
                visible: root.editMode
                // Solo ratón: con teclado se usa el menú (subir, bajar, columnas, alto)
                Accessible.ignored: true
                preventStealing: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                onPressed: mouse => root.dragStarted(mapToItem(null, mouse.x, mouse.y))
                onPositionChanged: mouse => root.dragMoved(mapToItem(null, mouse.x, mouse.y))
                onReleased: root.dragFinished(true)
                onCanceled: root.dragFinished(false)
            }

            Row {
                id: header
                spacing: Theme.spacingS
                anchors.verticalCenter: parent.verticalCenter

                DIcon {
                    name: root.editMode ? "drag_indicator" : root.iconName
                    size: Theme.iconSizeSmall
                    color: root.accentColor
                    anchors.verticalCenter: parent.verticalCenter
                }
                StyledText {
                    text: root.title
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.DemiBold
                    color: Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            StyledText {
                text: root.trailingText
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
                anchors.right: root.managed ? menuButton.left : parent.right
                anchors.rightMargin: root.managed ? Theme.spacingXS : 0
                anchors.verticalCenter: parent.verticalCenter
            }

            DActionButton {
                id: menuButton
                visible: root.managed
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                iconName: "more_vert"
                tooltipText: Tr.tr("Module menu")
                onClicked: root.menuOpen = !root.menuOpen
            }
        }

        // Menú dentro de la tarjeta: no abre otra ventana sobre el popout
        Flow {
            width: parent.width
            spacing: Theme.spacingXS
            visible: root.menuOpen

            DButton {
                variant: "tonal"
                iconName: "arrow_upward"
                text: Tr.tr("Move up")
                onClicked: root.moveRequested(-1)
            }
            DButton {
                variant: "tonal"
                iconName: "arrow_downward"
                text: Tr.tr("Move down")
                onClicked: root.moveRequested(1)
            }
            DButton {
                variant: "tonal"
                iconName: "width"
                text: root.span === 2 ? Tr.tr("1 column") : Tr.tr("2 columns")
                onClicked: root.sizeRequested({ w: root.span === 2 ? 1 : 2 })
            }
            DButton {
                variant: "tonal"
                iconName: "height"
                text: Tr.tr("Height: %1").arg([Tr.tr("auto"), Tr.tr("small"), Tr.tr("large")][root.rows])
                onClicked: root.sizeRequested({ h: (root.rows + 1) % 3 })
            }
            DButton {
                visible: root.configurable
                variant: "tonal"
                iconName: "tune"
                text: Tr.tr("Configure")
                onClicked: {
                    root.menuOpen = false;
                    root.configureRequested();
                }
            }
            DButton {
                variant: "tonal"
                iconName: "visibility_off"
                text: Tr.tr("Hide")
                onClicked: root.hideRequested()
            }
        }
    }

    DFlickable {
        x: Theme.spacingM
        anchors.top: head.bottom
        anchors.topMargin: Theme.spacingS
        width: head.width
        height: Math.max(0, root.height - y - Theme.spacingM)
        contentHeight: body.implicitHeight
        interactive: root.fixedHeight > 0 && contentHeight > height
        // Sin alto fijo la tarjeta no desplaza: la rueda debe llegar al popout
        wheelEnabled: interactive
        fadeEdges: false
        clip: true

        Column {
            id: body
            width: parent.width
            spacing: Theme.spacingS
        }
    }

    // Esquina para redimensionar
    DIcon {
        visible: root.editMode
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        name: "south_east"
        size: Theme.iconSizeSmall
        color: Theme.primary

        MouseArea {
            anchors.fill: parent
            anchors.margins: -Theme.spacingXS
            Accessible.ignored: true   // el teclado cambia el tamaño desde el menú
            preventStealing: true
            cursorShape: Qt.SizeFDiagCursor
            onPressed: mouse => root.resizeStarted(mapToItem(null, mouse.x, mouse.y))
            onPositionChanged: mouse => root.resizeMoved(mapToItem(null, mouse.x, mouse.y))
            onReleased: root.resizeFinished(true)
            onCanceled: root.resizeFinished(false)
        }
    }
}
