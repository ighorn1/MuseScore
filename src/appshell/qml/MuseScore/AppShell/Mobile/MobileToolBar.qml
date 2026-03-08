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

ToolBar {
    id: root

    background: Rectangle {
        color: ui.theme.backgroundSecondaryColor

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: ui.theme.strokeColor
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 4

        // Menu button
        ToolButton {
            id: menuButton
            icon.name: "menu"
            Layout.preferredWidth: root.height * 0.8
            Layout.preferredHeight: root.height * 0.8

            onClicked: {
                // TODO: Open mobile navigation drawer
            }
        }

        // Title
        Label {
            text: "MuseScore"
            font.pixelSize: 18
            font.bold: true
            color: ui.theme.fontPrimaryColor
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }

        // Undo
        ToolButton {
            icon.name: "undo"
            Layout.preferredWidth: root.height * 0.8
            Layout.preferredHeight: root.height * 0.8
        }

        // Redo
        ToolButton {
            icon.name: "redo"
            Layout.preferredWidth: root.height * 0.8
            Layout.preferredHeight: root.height * 0.8
        }

        // Play/Stop
        ToolButton {
            id: playButton
            property bool playing: false
            icon.name: playing ? "stop" : "play"
            Layout.preferredWidth: root.height * 0.8
            Layout.preferredHeight: root.height * 0.8

            onClicked: {
                playing = !playing
            }
        }
    }
}
