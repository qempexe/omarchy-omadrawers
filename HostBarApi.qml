pragma ComponentBehavior: Bound

import QtQuick
import qs.Ui

PluginBarApi {
    id: root

    property var source: null

    foreground: source ? source.foreground : "transparent"
    barForeground: source ? source.barForeground : "transparent"
    background: source ? source.background : "transparent"
    urgent: source ? source.urgent : "transparent"
    fontFamily: source ? String(source.fontFamily || "") : ""
    position: source ? String(source.position || "top") : "top"
    vertical: source ? source.vertical === true : false
    barSize: source ? Number(source.barSize || 0) : 0
    transparent: source ? source.transparent === true : false
    foregroundAnimationEnabled: source ? source.foregroundAnimationEnabled !== false : true
    activePopout: source ? source.activePopout : null
    clickTargets: source && source.clickTargets ? source.clickTargets : []
    layoutConfig: source && source.layoutConfig ? source.layoutConfig : ({})

    // Everything a hosted widget registers with the real bar is remembered here,
    // so releaseAll() can hand it back before the widget is destroyed. Otherwise
    // the bar keeps pointers to dead items (click targets / tooltip owners).
    property var _clickTargets: []
    property var _tipTargets: []

    function _forget(list, target) {
        var i = list.indexOf(target)
        if (i >= 0) list.splice(i, 1)
    }

    function releaseAll() {
        var clicks = root._clickTargets.slice()
        var tips = root._tipTargets.slice()
        root._clickTargets = []
        root._tipTargets = []
        for (var i = 0; i < tips.length; i++) {
            try {
                if (tips[i] && source && typeof source.hideTooltip === "function") source.hideTooltip(tips[i])
            } catch (e) { }
        }
        for (var j = 0; j < clicks.length; j++) {
            try {
                if (clicks[j] && source && typeof source.unregisterClickTarget === "function")
                    source.unregisterClickTarget(clicks[j])
            } catch (e) { }
        }
    }

    Component.onDestruction: root.releaseAll()

    // Members only some Omarchy versions have (4.6 added barHidden and sessionLocked and
    // dropped the center reveal ones): set only where the shell's PluginBarApi has them,
    // as a plain binding would stop this file from loading on the other versions.
    Component.onCompleted: {
        if ("barHidden" in root) root.barHidden = Qt.binding(() => root.source ? root.source.barHidden === true : false)
        if ("sessionLocked" in root) root.sessionLocked = Qt.binding(() => root.source ? root.source.sessionLocked === true : false)
        if ("centerSectionRevealHeld" in root)
            root.centerSectionRevealHeld = Qt.binding(() => root.source ? root.source.centerSectionRevealHeld === true : false)
        if ("_setCenterHoverRevealSuppressed" in root) {
            root._setCenterHoverRevealSuppressed = function(value) {
                if (root.source && typeof root.source.setCenterHoverRevealSuppressed === "function")
                    root.source.setCenterHoverRevealSuppressed(value)
            }
        }
    }

    _showTooltip: function(target, text) {
        if (target && root._tipTargets.indexOf(target) < 0) root._tipTargets.push(target)
        if (source && typeof source.showTooltip === "function") source.showTooltip(target, text)
    }
    _hideTooltip: function(target) {
        root._forget(root._tipTargets, target)
        if (source && typeof source.hideTooltip === "function") source.hideTooltip(target)
    }
    _registerClickTarget: function(target) {
        if (target && root._clickTargets.indexOf(target) < 0) root._clickTargets.push(target)
        if (source && typeof source.registerClickTarget === "function") source.registerClickTarget(target)
    }
    _unregisterClickTarget: function(target) {
        root._forget(root._clickTargets, target)
        if (source && typeof source.unregisterClickTarget === "function") source.unregisterClickTarget(target)
    }
    _requestPopout: function(owner) {
        if (source && typeof source.requestPopout === "function") source.requestPopout(owner)
    }
    _releasePopout: function(owner) {
        if (source && typeof source.releasePopout === "function") source.releasePopout(owner)
    }
    _switchPanelFrom: function(owner, direction) {
        return source && typeof source.switchPanelFrom === "function"
            ? source.switchPanelFrom(owner, direction) : false
    }
    _targetBelongsToWindow: function(target, window) {
        return source && typeof source.targetBelongsToWindow === "function"
            ? source.targetBelongsToWindow(target, window) : false
    }
    _moduleWidgets: function(id) {
        return source && typeof source.moduleWidgets === "function" ? source.moduleWidgets(id) : []
    }
    _run: function(command) {
        if (source && typeof source.run === "function") source.run(command)
    }
    _notePopoutCard: function(card) {
        if (source && typeof source.notePopoutCard === "function") source.notePopoutCard(card)
    }
    _popoutCardFor: function(owner) {
        return source && typeof source.popoutCardFor === "function" ? source.popoutCardFor(owner) : null
    }
}
