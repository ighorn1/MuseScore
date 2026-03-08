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

    property int currentIndex: 0

    background: Rectangle {
        color: ui.theme.backgroundSecondaryColor

        Rectangle {
            anchors.top: parent.top
            width: parent.width
            height: 1
            color: ui.theme.strokeColor
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Repeater {
            model: [
                { icon: "score", label: qsTrc("appshell", "Score") },
                { icon: "palette", label: qsTrc("appshell", "Palette") },
                { icon: "note-input", label: qsTrc("appshell", "Notes") },
                { icon: "mixer", label: qsTrc("appshell", "Mixer") }
            ]

            delegate: ToolButton {
                Layout.fillWidth: true
                Layout.fillHeight: true

                contentItem: ColumnLayout {
                    spacing: 2
                    anchors.centerIn: parent

                    Label {
                        text: modelData.icon
                        font.pixelSize: 20
                        Layout.alignment: Qt.AlignHCenter
                        color: root.currentIndex === index
                               ? ui.theme.accentColor
                               : ui.theme.fontPrimaryColor
                    }

                    Label {
                        text: modelData.label
                        font.pixelSize: 10
                        Layout.alignment: Qt.AlignHCenter
                        color: root.currentIndex === index
                               ? ui.theme.accentColor
                               : ui.theme.fontSecondaryColor
                    }
                }

                onClicked: {
                    root.currentIndex = index
                }
            }
        }
    }
}
