pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

Popup {
    id: editor

    required property var controller
    property string editingId: ""
    property var draft: ({})
    property string error: ""
    property string colorKey: "readabilityColor"
    property int selectedLayer: 0
    readonly property var activeLayer: (draft.layerStyles || [])[selectedLayer] || ({})
    readonly property var activeStyle: Object.assign({}, draft, activeLayer.style || ({}), {
                                                         readabilityDim: draft.readabilityDim || 0
                                                     })
    readonly property var previewElements: controller.liveElements.some(e => e.kind === "text")
                                           ? controller.liveElements.filter(e => e.kind === "text") :
                                             (draft.layerStyles || []).map((layer, index)
                                                                           => Object.assign({
                                                                                                uid: "layer-style-sample-"
                                                                                                     + index,
                                                                                                kind: "text",
                                                                                                binding: layer.binding
                                                                                                         || "None",
                                                                                                text: layer.name
                                                                                                      || "Sing to the Lord",
                                                                                                color: "#FFFFFF",
                                                                                                fontSize: 90
                                                                                            }, layer.attributes))

    function setField(key, value) {
        let next = Object.assign({}, draft);
        if (key === "readabilityDim")
            next[key] = value;
        else {
            let layers = (draft.layerStyles || []).slice();
            if (!layers[selectedLayer])
                return;
            let style = Object.assign({}, activeStyle);
            delete style.layerStyles;
            style[key] = value;
            layers[selectedLayer] = Object.assign({}, activeLayer, {
                                                      style: style
                                                  });
            next.layerStyles = layers;
        }
        draft = next;
    }

    function setAttribute(key, value) {
        let layers = draft.layerStyles.slice();
        let attrs = Object.assign({}, activeLayer.attributes);
        attrs[key] = value;
        attrs.x = Math.max(0, Math.min(attrs.x, 1919));
        attrs.y = Math.max(0, Math.min(attrs.y, 1079));
        attrs.width = Math.max(1, Math.min(attrs.width, 1920 - attrs.x));
        attrs.height = Math.max(1, Math.min(attrs.height, 1080 - attrs.y));
        layers[selectedLayer] = Object.assign({}, activeLayer, {
                                                  attributes: attrs
                                              });
        draft = Object.assign({}, draft, {
                                  layerStyles: layers
                              });
    }

    function captureLayers() {
        const source = controller.liveElements.filter(e => e.kind === "text");
        if (!source.length)
            source.push({
                            name: "Lyrics",
                            binding: "None",
                            x: 160,
                            y: 330,
                            width: 1600,
                            height: 420,
                            fontSize: 90,
                            fontFamily: "Arial",
                            alignment: "center"
                        });
        let occurrences = ({});
        const base = Object.assign({}, draft);
        delete base.layerStyles;
        return source.slice(0, 128).map((layer, index) => {
            const binding = layer.binding || "None";
            const occurrence = occurrences[binding] || 0;
            occurrences[binding] = occurrence + 1;
            const x = Math.max(0, Math.min(layer.x || 0, 1919));
            const y = Math.max(0, Math.min(layer.y || 0, 1079));
            return {
                name: layer.name || binding || "Text " + (index + 1),
                binding: binding,
                occurrence: occurrence,
                index: index,
                attributes: {
                    x: x,
                    y: y,
                    width: Math.max(1, Math.min(layer.width || 400, 1920 - x)),
                    height: Math.max(1, Math.min(layer.height || 200, 1080 - y)),
                    alignment: layer.alignment || "left",
                    verticalAlignment: layer.verticalAlignment || "top"
                },
                style: Object.assign({}, base, {
                                         readabilityFontFamily: layer.fontFamily || "Arial",
                                         readabilityBold: (layer.fontWeight || 400) >= 600,
                                         readabilityItalic: layer.italic || false,
                                         readabilityUnderline: layer.underline || false,
                                         readabilityFontSize: Math.max(8, Math.min(layer.fontSize
                                                                                   || 36, 400))
                                     })
            };
        });
    }

    function begin(create) {
        const entry = controller.compositionTextPresets.find(p => p.value
                                                                  === controller.compositionTextPreset);
        editingId = !create && entry && entry.custom ? entry.value : "";
        nameField.text = editingId ? entry.text : "My layer style";
        draft = Object.assign({
                                  readabilityColor: "#FFFFFF",
                                  readabilityOutlineColor: "#101010",
                                  readabilityOutlineWidth: 0,
                                  readabilityShadow: true,
                                  readabilityShadowColor: "#000000",
                                  readabilityShadowOpacity: 0.9,
                                  readabilityShadowBlur: 0.35,
                                  readabilityShadowOffset: 3,
                                  readabilityBacking: "#00000000",
                                  readabilityDim: 0
                              }, controller.compositionTextStyle);
        if (!(draft.layerStyles || []).length)
            draft = Object.assign({}, draft, {
                                      layerStyles: captureLayers()
                                  });
        selectedLayer = 0;
        error = "";
        open();
    }

    function save(copy) {
        const id = controller.saveTextPreset(nameField.text, draft, copy ? "" : editingId);
        if (!id) {
            error = controller.status;
            return;
        }
        controller.compositionTextPreset = id;
        close();
    }

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(840, parent.width - 40)
    height: Math.min(740, parent.height - 40)
    padding: 20
    modal: true
    focus: true
    objectName: "textPresetEditor"

    background: SquircleSurface {
        color: LibraryStyle.panel
        border.color: LibraryStyle.border
    }
    contentItem: ColumnLayout {
        spacing: 14

        RowLayout {
            LibraryCaption {
                font.pixelSize: LibraryStyle.typeDialog
                color: LibraryStyle.text
                text: editor.editingId ? "Edit layer style" : "New layer style"
                Layout.fillWidth: true
            }

            LibraryButton {
                text: "Cancel"

                onClicked: editor.close()
            }
        }

        LibraryField {
            id: nameField

            objectName: "textPresetName"
            placeholderText: "Style name"
            Accessible.name: "Layer style name"
            maximumLength: 80
            Layout.fillWidth: true
        }

        LibraryCaption {
            text: "Arrange and style each text layer."
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(210, editor.height * 0.29)
            color: "#080808"
            clip: true

            SlideRenderer {
                anchors.centerIn: parent
                scale: Math.min(parent.width / 1920, parent.height / 1080)
                backgroundColor: editor.controller.compositionBackground.background || "#404040"
                backgroundFill: editor.controller.compositionBackground.backgroundFill || ({})
                ambientOpacity: editor.controller.compositionBackground.ambientOpacity || 0
                elements: editor.previewElements
                textOnly: true
                transparentBackground: true
                textAppearance: editor.draft
                videoEnabled: editor.opened
                decodeAudio: false
                playing: false
                audible: false
            }
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
                width: parent.width
                spacing: 12

                LibraryCombo {
                    Layout.fillWidth: true
                    model: editor.draft.layerStyles || []
                    textRole: "name"
                    currentIndex: editor.selectedLayer
                    Accessible.name: "Text layer to style"
                    placeholderText: "Select a text layer…"

                    onActivated: index => editor.selectedLayer = index
                }

                GridLayout {
                    columns: 4
                    Layout.fillWidth: true

                    Repeater {
                        model: [
                            {
                                key: "x",
                                label: "X",
                                max: 1919
                            },
                            {
                                key: "y",
                                label: "Y",
                                max: 1079
                            },
                            {
                                key: "width",
                                label: "Width",
                                max: 1920
                            },
                            {
                                key: "height",
                                label: "Height",
                                max: 1080
                            }
                        ]

                        ColumnLayout {
                            required property var modelData

                            Layout.fillWidth: true

                            LibraryCaption {
                                text: parent.modelData.label
                            }

                            SpinBox {
                                Layout.fillWidth: true
                                from: parent.modelData.key === "width" || parent.modelData.key
                                      === "height" ? 1 : 0
                                to: parent.modelData.max
                                editable: true
                                value: Math.round((editor.activeLayer.attributes || (
                                                       {}))[parent.modelData.key] || 0)
                                Accessible.name: "Layer " + parent.modelData.label

                                onValueModified: editor.setAttribute(parent.modelData.key, value)
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    LibraryField {
                        Layout.fillWidth: true
                        text: editor.activeStyle.readabilityFontFamily || "Arial"
                        leadingIcon: "type"
                        Accessible.name: "Layer font family"

                        onEditingFinished: {
                            if (text.trim().length)
                                editor.setField("readabilityFontFamily", text.trim());
                        }
                    }

                    SpinBox {
                        from: 8
                        to: 400
                        editable: true
                        value: editor.activeStyle.readabilityFontSize || 36
                        Accessible.name: "Layer font size"
                        textFromValue: function (value, locale) {
                            return value + " px";
                        }
                        valueFromText: function (text, locale) {
                            return parseInt(text, 10);
                        }

                        onValueModified: editor.setField("readabilityFontSize", value)
                    }
                }

                RowLayout {
                    Repeater {
                        model: [
                            {
                                key: "readabilityBold",
                                label: "Bold"
                            },
                            {
                                key: "readabilityItalic",
                                label: "Italic"
                            },
                            {
                                key: "readabilityUnderline",
                                label: "Underline"
                            }
                        ]

                        LibraryButton {
                            required property var modelData

                            text: modelData.label
                            checked: editor.activeStyle[modelData.key] === true
                            Accessible.name: "Layer " + modelData.label

                            onClicked: editor.setField(modelData.key, !checked)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    LibraryCombo {
                        Layout.fillWidth: true
                        model: ["Left", "Centre", "Right", "Justify"]
                        currentIndex: ["left", "center", "right", "justify"].indexOf((
                                                                                         editor.activeLayer.attributes
                                                                                         || ({})).alignment
                                                                                     || "left")
                        Accessible.name: "Layer horizontal alignment"

                        onActivated: index => editor.setAttribute("alignment", ["left", "center",
                                                                                "right", "justify"][index])
                    }

                    LibraryCombo {
                        Layout.fillWidth: true
                        model: ["Top", "Middle", "Bottom"]
                        currentIndex: ["top", "center", "bottom"].indexOf((
                                                                              editor.activeLayer.attributes
                                                                              || ({})).verticalAlignment
                                                                          || "top")
                        Accessible.name: "Layer vertical alignment"

                        onActivated: index => editor.setAttribute("verticalAlignment", ["top",
                                                                                        "center", "bottom"][index])
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 18
                    rowSpacing: 10

                    Repeater {
                        model: [
                            {
                                key: "readabilityColor",
                                label: "Text colour"
                            },
                            {
                                key: "readabilityOutlineColor",
                                label: "Outline colour"
                            },
                            {
                                key: "readabilityShadowColor",
                                label: "Shadow colour"
                            },
                            {
                                key: "readabilityBacking",
                                label: "Text background (ARGB)"
                            }
                        ]

                        ColumnLayout {
                            required property var modelData

                            Layout.fillWidth: true

                            LibraryCaption {
                                text: parent.modelData.label
                            }

                            ColorField {
                                Layout.fillWidth: true
                                label: parent.modelData.label
                                value: editor.activeStyle[parent.modelData.key] || "#00000000"

                                onCommitted: value => editor.setField(parent.modelData.key, value)
                                onPickerRequested: {
                                    editor.colorKey = parent.modelData.key;
                                    picker.selectedColor = value;
                                    picker.open();
                                }
                            }
                        }
                    }
                }

                CheckBox {
                    text: "Text shadow"
                    checked: editor.activeStyle.readabilityShadow === true

                    onToggled: editor.setField("readabilityShadow", checked)
                }

                Repeater {
                    model: [
                        {
                            key: "readabilityOutlineWidth",
                            label: "Outline width",
                            max: 12,
                            factor: 1,
                            suffix: " px"
                        },
                        {
                            key: "readabilityShadowOpacity",
                            label: "Shadow opacity",
                            max: 100,
                            factor: 100,
                            suffix: "%"
                        },
                        {
                            key: "readabilityShadowBlur",
                            label: "Shadow softness",
                            max: 100,
                            factor: 100,
                            suffix: "%"
                        },
                        {
                            key: "readabilityShadowOffset",
                            label: "Shadow distance",
                            max: 20,
                            factor: 1,
                            suffix: " px"
                        },
                        {
                            key: "readabilityDim",
                            label: "Background dimming",
                            max: 85,
                            factor: 100,
                            suffix: "%"
                        }
                    ]

                    RowLayout {
                        required property var modelData

                        Layout.fillWidth: true

                        LibraryCaption {
                            text: parent.modelData.label
                            Layout.preferredWidth: 145
                        }

                        Slider {
                            Layout.fillWidth: true
                            from: 0
                            to: parent.modelData.max
                            stepSize: 1
                            value: (editor.activeStyle[parent.modelData.key] || 0)
                                   * parent.modelData.factor
                            Accessible.name: parent.modelData.label

                            onMoved: editor.setField(parent.modelData.key, value
                                                     / parent.modelData.factor)
                        }

                        LibraryCaption {
                            text: Math.round((editor.activeStyle[parent.modelData.key] || 0)
                                             * parent.modelData.factor) + parent.modelData.suffix
                            Layout.preferredWidth: 45
                        }
                    }
                }
            }
        }

        LibraryCaption {
            text: editor.error
            visible: text.length > 0
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true

            LibraryButton {
                text: "Delete"
                visible: editor.editingId.length > 0

                onClicked: {
                    if (editor.controller.deleteTextPreset(editor.editingId))
                        editor.close();
                    else
                        editor.error = "Could not delete the preset.";
                }
            }

            Item {
                Layout.fillWidth: true
            }

            LibraryButton {
                text: "Save a copy"
                visible: editor.editingId.length > 0

                onClicked: editor.save(true)
            }

            LibraryButton {
                text: "Save & use"
                accented: true
                enabled: nameField.text.trim().length > 0

                onClicked: editor.save(false)
            }
        }
    }

    ColorDialog {
        id: picker

        options: ColorDialog.ShowAlphaChannel

        onAccepted: editor.setField(editor.colorKey, selectedColor.toString())
    }
}
