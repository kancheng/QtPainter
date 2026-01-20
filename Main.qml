import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: window
    width: 1000
    height: 700
    visible: true
    title: "Simple Painter"

    // Drawing-related properties
    property color currentColor: "#000000"  // Currently selected color
    property int brushSize: 5  // Brush size
    property bool isDrawing: false  // Whether user is currently drawing
    property var lastPoint: Qt.point(0, 0)  // Last drawing point

    // 主布局
    Column {
        anchors.fill: parent
        spacing: 0

        // Toolbar
        Rectangle {
            id: toolbar
            width: parent.width
            height: 80
            color: "#f0f0f0"
            border.color: "#d0d0d0"
            border.width: 1

            Row {
                anchors.centerIn: parent
                spacing: 20

                // Color selection label
                Text {
                    text: "Color:"
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: 14
                }

                // Color selection button group
                Row {
                    spacing: 5
                    anchors.verticalCenter: parent.verticalCenter

                    // Preset color buttons
                    Repeater {
                        model: ["#000000", "#FF0000", "#00FF00", "#0000FF", "#FFFF00", "#FF00FF", "#00FFFF", "#FFFFFF"]
                        Rectangle {
                            width: 30
                            height: 30
                            radius: 4
                            color: modelData
                            border.color: currentColor === modelData ? "#0066CC" : "#999999"
                            border.width: currentColor === modelData ? 3 : 1

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    currentColor = modelData
                                }
                            }
                        }
                    }
                }

                // Separator
                Rectangle {
                    width: 1
                    height: 40
                    color: "#d0d0d0"
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Brush size label
                Text {
                    text: "Brush Size:"
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: 14
                }

                // Brush size slider
                Slider {
                    id: brushSizeSlider
                    width: 150
                    from: 1
                    to: 50
                    value: brushSize
                    anchors.verticalCenter: parent.verticalCenter
                    onValueChanged: {
                        brushSize = Math.round(value)
                    }
                }

                // Brush size text display
                Text {
                    text: brushSize
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: 14
                    width: 30
                }

                // Separator
                Rectangle {
                    width: 1
                    height: 40
                    color: "#d0d0d0"
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Clear button
                Button {
                    text: "Clear"
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: {
                        canvas.clearCanvas()
                    }
                }
            }
        }

        // Canvas area
        Rectangle {
            id: canvasContainer
            width: parent.width
            height: parent.height - toolbar.height
            color: "#ffffff"

            Canvas {
                id: canvas
                anchors.fill: parent

                // Function to clear the canvas
                function clearCanvas() {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, canvas.width, canvas.height)
                    requestPaint()
                }

                // Painting context
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.lineWidth = brushSize
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.strokeStyle = currentColor
                }

                // Mouse pressed event
                MouseArea {
                    anchors.fill: parent
                    onPressed: function(mouse) {
                        isDrawing = true
                        lastPoint = Qt.point(mouse.x, mouse.y)
                        var ctx = canvas.getContext("2d")
                        ctx.save()
                        ctx.lineWidth = brushSize
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.strokeStyle = currentColor
                        ctx.beginPath()
                        ctx.moveTo(mouse.x, mouse.y)
                        ctx.lineTo(mouse.x, mouse.y)
                        ctx.stroke()
                        ctx.restore()
                        canvas.requestPaint()
                    }

                    // Mouse move event
                    onPositionChanged: function(mouse) {
                        if (isDrawing) {
                            var ctx = canvas.getContext("2d")
                            ctx.save()
                            ctx.lineWidth = brushSize
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.strokeStyle = currentColor
                            ctx.beginPath()
                            ctx.moveTo(lastPoint.x, lastPoint.y)
                            ctx.lineTo(mouse.x, mouse.y)
                            ctx.stroke()
                            ctx.restore()
                            lastPoint = Qt.point(mouse.x, mouse.y)
                            canvas.requestPaint()
                        }
                    }

                    // Mouse released event
                    onReleased: function(mouse) {
                        if (isDrawing) {
                            var ctx = canvas.getContext("2d")
                            ctx.save()
                            ctx.lineWidth = brushSize
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.strokeStyle = currentColor
                            ctx.beginPath()
                            ctx.moveTo(lastPoint.x, lastPoint.y)
                            ctx.lineTo(mouse.x, mouse.y)
                            ctx.stroke()
                            ctx.restore()
                            canvas.requestPaint()
                            isDrawing = false
                        }
                    }
                }
            }
        }
    }
}
