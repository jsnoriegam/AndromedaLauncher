/*****************************************************************************
 *   Copyright (C) 2013-2014 by Eike Hein <hein@kde.org>                     *
 *   Copyright (C) 2021 by Prateek SU <pankajsunal123@gmail.com>             *
 *   Copyright (C) 2022 by Friedrich Schriewer <friedrich.schriewer@gmx.net> *
 *                                                                           *
 *   This program is free software; you can redistribute it and/or modify    *
 *   it under the terms of the GNU General Public License as published by    *
 *   the Free Software Foundation; either version 2 of the License, or       *
 *   (at your option) any later version.                                     *
 *                                                                           *
 *   This program is distributed in the hope that it will be useful,         *
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of          *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the           *
 *   GNU General Public License for more details.                            *
 *                                                                           *
 *   You should have received a copy of the GNU General Public License       *
 *   along with this program; if not, write to the                           *
 *   Free Software Foundation, Inc.,                                         *
 *   51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA .          *
 ****************************************************************************/

import QtQuick 2.15
import QtQuick.Layouts 1.15

import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core as PlasmaCore

import org.kde.kirigami as Kirigami

Item {
    id: root

    property QtObject dashWindow: null
    property real lastToggleTime: 0
    property real lastClosedTime: 0

    readonly property bool useCustomButtonImage: Plasmoid.configuration.useCustomButtonImage
        && String(Plasmoid.configuration.customButtonImage || "").length > 0

    function togglePopup() {
        const now = Date.now();

        // The panel can deliver both the MouseArea click and Plasmoid.activated
        // for a single press. Ignore the duplicate activation.
        if (now - root.lastToggleTime < 250) {
            return;
        }
        root.lastToggleTime = now;

        if (!root.dashWindow) {
            return;
        }

        if (root.dashWindow.visible) {
            root.dashWindow.visible = false;
        } else if (now - root.lastClosedTime >= 250) {
            // hideOnWindowDeactivate already closed the popup when the click
            // reached the panel icon; don't immediately reopen it.
            root.dashWindow.visible = true;
        }
    }

    Connections {
        target: root.dashWindow

        function onVisibleChanged() {
            if (root.dashWindow && !root.dashWindow.visible) {
                root.lastClosedTime = Date.now();
            }
        }
    }

    Kirigami.Icon {
        id: buttonIcon

        width: Plasmoid.configuration.activationIndicator ? parent.width * 0.65 : parent.width
        height: Plasmoid.configuration.activationIndicator ? parent.height * 0.65 : parent.height
        anchors.centerIn: parent

        source: root.useCustomButtonImage ? Plasmoid.configuration.customButtonImage : Plasmoid.configuration.icon

        active: mouseArea.containsMouse

        smooth: true

        Rectangle {
            id: indicator
            width: 0
            anchors.horizontalCenter: parent.horizontalCenter
            height: 3
            radius: 10
            y: parent.height + height
            color: Plasmoid.configuration.indicatorColor
            visible: Plasmoid.configuration.activationIndicator

            states: [
                State {
                    name: "inactive"
                    when: !root.dashWindow || !root.dashWindow.visible
                    PropertyChanges {
                        target: indicator
                        width: 0
                    }
                },
                State {
                    name: "active"
                    when: root.dashWindow && root.dashWindow.visible
                    PropertyChanges {
                        target: indicator
                        width: parent.width * 0.65
                    }
                }
            ]
            transitions: [
                Transition {
                    NumberAnimation { properties: "width"; duration: 60 }
                }
            ]
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent

        hoverEnabled: true

        onClicked: {
            root.togglePopup();
        }
    }

    Component {
        id: menuRepresentationComponent
        MenuRepresentation { }
    }

    Component.onCompleted: {
        dashWindow = menuRepresentationComponent.createObject(root);
        Plasmoid.activated.connect(root.togglePopup);
    }
}
