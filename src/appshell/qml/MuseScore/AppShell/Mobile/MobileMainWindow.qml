/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-Studio-CLA-applies
 *
 * MuseScore Studio
 * Music Composition & Notation
 *
 * Copyright (C) 2024 MuseScore Limited
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Muse.Ui

ApplicationWindow {
    id: root

    objectName: "MobileMainWindow"

    visible: true
    visibility: Window.FullScreen

    color: ui.theme.backgroundPrimaryColor

    // Mobile-specific properties
    readonly property real scaleFactor: {
        // Scale UI elements for touch on high-DPI displays
        var dpi = Screen.pixelDensity * 25.4
        if (dpi > 400) return 2.0
        if (dpi > 300) return 1.75
        if (dpi > 200) return 1.5
        return 1.25
    }

    header: MobileToolBar {
        id: toolbar
        height: 48 * root.scaleFactor
    }

    StackView {
        id: contentStack
        anchors.fill: parent

        initialItem: mobileScoreView
    }

    Component {
        id: mobileScoreView
        MobileScoreView {
            scaleFactor: root.scaleFactor
        }
    }

    // Bottom navigation bar for mobile
    footer: MobileBottomBar {
        id: bottomBar
        height: 56 * root.scaleFactor
    }
}
