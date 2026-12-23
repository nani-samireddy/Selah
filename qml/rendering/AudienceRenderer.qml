pragma ComponentBehavior: Bound
import QtQuick

// One live renderer/decoder set, with alternating frozen GPU textures. Fades use
// the shared output clock, never a per-window animation or CPU frame readback.
Item {
    id: audience

    required property var controller
    property bool active: true
    property bool playing: controller.defaultImageShowing || controller.playing
    property bool audible: false
    property bool videoEnabled: true
    property bool transparentBackground: false
    property bool frontIsA: true
    property bool participating: false
    readonly property bool shadersAvailable: GraphicsInfo.api !== GraphicsInfo.Software
    readonly property bool composing: controller.compositionEnabled &&
                                      !controller.defaultImageShowing

    function probe() {
        return composing ? backdrop.probe().concat(content.probe()) : content.probe();
    }

    width: 1920
    height: 1080

    onActiveChanged: participating = false

    Connections {
        function onTransitionStarting() {
            if (audience.active && audience.shadersAvailable) {
                audience.frontIsA = !audience.frontIsA;
                audience.participating = true;
            }
        }

        function onTransitionChanged() {
            if (!audience.controller.transitioning)
                audience.participating = false;
        }

        target: audience.controller
    }

    // The background is outside the lyric transition buffers, so neither a
    // text cue nor a clear-text animation freezes/recreates its video player.
    SlideRenderer {
        id: backdrop

        textAppearance: audience.composing ? audience.controller.compositionTextStyle : ({})
        visible: audience.composing
        elements: audience.composing ? audience.controller.compositionBackground.elements || [] : []
        backgroundColor: audience.controller.audienceBackground
        backgroundFill: audience.controller.audienceFill
        ambientOpacity: audience.controller.audienceAmbientOpacity
        transparentBackground: audience.transparentBackground
        playing: audience.active && audience.playing
        videoEnabled: audience.videoEnabled
        decodeAudio: false
        audible: false
        showErrors: false
    }

    SlideRenderer {
        id: content

        textAppearance: audience.composing ? Object.assign({},
                                                           audience.controller.compositionTextStyle,
                                                           {
                                                               readabilityDim: 0
                                                           }) : ({})
        elements: audience.composing ? audience.controller.audienceElements.filter(layer => !(
                                                                                                audience.controller.compositionBackground.elements
                                                                                                || []).some(
                                                                                                background
                                                                                                => background.uid
                                                                                                   === layer.uid)) :
                                       audience.controller.audienceElements
        backgroundColor: audience.controller.audienceBackground
        backgroundFill: audience.controller.audienceFill
        ambientOpacity: audience.controller.audienceAmbientOpacity
        clearText: audience.controller.textCleared
        transparentBackground: audience.transparentBackground || audience.composing
        playing: audience.active && audience.playing
        audible: audience.active && audience.audible
        videoEnabled: audience.videoEnabled
        decodeAudio: false
        showErrors: false
    }

    ShaderEffectSource {
        id: bufferA

        anchors.fill: parent
        sourceItem: audience.shadersAvailable ? content : null
        live: audience.frontIsA
        hideSource: audience.shadersAvailable
        visible: false
        textureSize: Qt.size(1920, 1080)
    }

    ShaderEffectSource {
        id: bufferB

        anchors.fill: parent
        sourceItem: audience.shadersAvailable ? content : null
        live: !audience.frontIsA
        hideSource: audience.shadersAvailable
        visible: false
        textureSize: Qt.size(1920, 1080)
    }

    ShaderEffect {
        property var outgoing: audience.frontIsA ? bufferB : bufferA
        property var incoming: audience.frontIsA ? bufferA : bufferB
        property int effect: audience.controller.transitionEffect
        property int foregroundOnly: audience.composing ? 1 : 0
        property real progress: audience.participating ? audience.controller.transitionProgress : 1

        anchors.fill: parent
        visible: audience.shadersAvailable
        fragmentShader: "qrc:/shaders/crossfade.frag.qsb"
    }
}
