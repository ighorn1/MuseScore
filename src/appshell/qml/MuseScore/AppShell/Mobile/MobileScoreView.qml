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

import Muse.Ui

Item {
    id: root

    property real scaleFactor: 1.0

    // Pinch-to-zoom support for score viewing
    PinchArea {
        id: pinchArea
        anchors.fill: parent

        property real minScale: 0.5
        property real maxScale: 3.0
        property real currentScale: 1.0

        onPinchStarted: {
            // Store initial scale
        }

        onPinchUpdated: function(pinch) {
            var newScale = currentScale * pinch.scale
            newScale = Math.max(minScale, Math.min(maxScale, newScale))
            scoreContent.scale = newScale
        }

        onPinchFinished: function(pinch) {
            currentScale = scoreContent.scale
        }

        // Flickable for scrolling the score
        Flickable {
            id: scoreFlickable
            anchors.fill: parent
            contentWidth: scoreContent.width * scoreContent.scale
            contentHeight: scoreContent.height * scoreContent.scale
            clip: true

            flickDeceleration: 1500
            maximumFlickVelocity: 4000

            // Score content placeholder
            Item {
                id: scoreContent
                width: root.width * 2
                height: root.height * 3
                transformOrigin: Item.TopLeft

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 20
                    color: ui.theme.backgroundPrimaryColor
                    radius: 4

                    Label {
                        anchors.centerIn: parent
                        text: qsTrc("appshell", "Score View")
                        font.pixelSize: 24 * root.scaleFactor
                        color: ui.theme.fontSecondaryColor
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
            ScrollBar.horizontal: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
        }
    }

    // Tap handler for note selection
    TapHandler {
        onTapped: function(eventPoint) {
            // TODO: Convert tap position to score coordinates and select element
        }

        onLongPressed: function() {
            // TODO: Show context menu for selected element
        }
    }
}
