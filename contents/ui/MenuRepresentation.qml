/*****************************************************************************
 *   Copyright (C) 2014 by Weng Xuetian <wengxt@gmail.com>                   *
 *   Copyright (C) 2013-2017 by Eike Hein <hein@kde.org>                     *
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
import QtQml 2.15

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents

import org.kde.plasma.plasmoid 2.0
import org.kde.kirigami as Kirigami

PlasmaCore.Dialog {
    id: root

    objectName: "popupWindow"
    flags: Qt.WindowStaysOnTopHint

    location: Plasmoid.configuration.floating || Plasmoid.configuration.launcherPosition == 2 ? PlasmaCore.Types.Floating : Plasmoid.location
    hideOnWindowDeactivate: true

    Plasmoid.status: root.visible ? PlasmaCore.Types.RequiresAttentionStatus : PlasmaCore.Types.PassiveStatus

    property int iconSpacing: Plasmoid.configuration.iconSpacing

    property int iconSize: { 
      switch(Plasmoid.configuration.appsIconSize){
        case 0: return Kirigami.Units.iconSizes.smallMedium;
        case 1: return Kirigami.Units.iconSizes.medium;
        case 2: return Kirigami.Units.iconSizes.large;
        case 3: return Kirigami.Units.iconSizes.huge;
        default: return 64
      }
    }

    property int cellSizeHeight: iconSize
                                     + Kirigami.Units.gridUnit * 2
                                     + (2 * Math.max(highlightItemSvg.margins.top + highlightItemSvg.margins.bottom,
                                                     highlightItemSvg.margins.left + highlightItemSvg.margins.right))
    property int cellSizeWidth: cellSizeHeight //+ Kirigami.Units.gridUnit

    readonly property int gridCellWidth: cellSizeWidth + iconSpacing
    readonly property int gridCellHeight: cellSizeHeight + iconSpacing

    property int rows: Plasmoid.configuration.numberOfRows
    
    onVisibleChanged: {
        if (!visible) {
            reset();
        } else {
            var pos = popupPosition(width, height);
            x = pos.x;
            y = pos.y;
            requestActivate();
        }
    }

    onHeightChanged: {
        var pos = popupPosition(width, height);
        x = pos.x;
        y = pos.y;
    }

    onWidthChanged: {
        var pos = popupPosition(width, height);
        x = pos.x;
        y = pos.y;
    }

    function toggle() {
      root.visible = false;
    }

    function reset() {
        main.reset()
    }

    function popupPosition(width, height) {
        var screen = kicker.screenGeometry;

        var anchor = (typeof parent !== "undefined" && parent !== null) ? parent : null;
        var anchorHeight = (anchor && anchor.height !== undefined) ? anchor.height : 0;
        var anchorWidth = (anchor && anchor.width !== undefined) ? anchor.width : 0;

        var offset = 0

        if (Plasmoid.configuration.offsetX > 0 && Plasmoid.configuration.floating) {
          offset = Plasmoid.configuration.offsetX
        } else {
          offset = Plasmoid.configuration.floating ? anchorHeight * 0.35 : 0
        }

        // Fall back to bottom-left of screen area when the applet is on the desktop or floating.
        var x = offset;
        var y = screen.height - height - offset;
        var horizMidPoint = screen.x + (screen.width / 2);
        var vertMidPoint = screen.y + (screen.height / 2);

        var appletTopLeft;
        if (anchor && anchor.mapToGlobal) {
            appletTopLeft = anchor.mapToGlobal(0, 0);
        } else {
            // No visual anchor available: use the screen edge where the panel lives.
            var fallbackX = screen.x + (screen.width - anchorWidth) / 2;
            var fallbackY = Plasmoid.location === PlasmaCore.Types.TopEdge ? screen.y : screen.y + screen.height - anchorHeight;
            appletTopLeft = Qt.point(fallbackX, fallbackY);
        }

        if (Plasmoid.configuration.launcherPosition != 0){
          x = horizMidPoint - width / 2;
        } else {
          x = (appletTopLeft.x < horizMidPoint) ? screen.x : (screen.x + screen.width) - width;
          if (Plasmoid.configuration.floating) {
            if (appletTopLeft.x < horizMidPoint) {
              x += offset
            } else if (appletTopLeft.x + width > horizMidPoint){
              x -= offset
            }
          }
        }

        if (Plasmoid.configuration.launcherPosition != 2){
          if (Plasmoid.location == PlasmaCore.Types.TopEdge) {
            if (Plasmoid.configuration.floating) {
              /*this is floatingAvatar.width*/
              if (Plasmoid.configuration.offsetY > 0) {
                offset = (125 * 1) / 2 + Plasmoid.configuration.offsetY
              } else {
                offset = (125 * 1) / 2 + anchorHeight * 0.125
              }
            }
            y = screen.y + anchorHeight + panelSvg.margins.bottom + offset;
          } else {
            if (Plasmoid.configuration.offsetY > 0) {
              offset = Plasmoid.configuration.offsetY
            }
            y = screen.y + screen.height - anchorHeight - height - panelSvg.margins.top - offset * 2.5;
          }
        } else {
          y = vertMidPoint - height / 2
        }

        return Qt.point(x, y);
    }

    FocusScope {
        id: fs
        focus: true

        readonly property int contentWidth: (root.gridCellWidth * Plasmoid.configuration.numberColumns) + scrollBarMetrics.width + innerPadding * 2
        readonly property int contentHeight: main.headerLabelRow.height
                                              + main.searchBar.height
                                              + main.contentY.y
                                              + main.itemSpacing * 3
                                              + (root.gridCellHeight * rows)
                                              + innerPadding / 2

        // We want the MainView to have an uniform margin through different plasma themes
        property real innerPadding: 15 

        // PlasmaCore.Dialog sizes itself from mainItem when it has no layout
        // hints. Keep an explicit size so the dialog is never empty, and
        // reapply it whenever the available content size changes.
        width: contentWidth
        height: contentHeight
        onContentWidthChanged: width = contentWidth
        onContentHeightChanged: height = contentHeight

        Item {
          id: dialogContent

          x: - dialogSvg.margins.left
          y: - dialogSvg.margins.top
          width: parent.width + dialogSvg.margins.left + dialogSvg.margins.right
          height: parent.height + dialogSvg.margins.top + dialogSvg.margins.bottom

          MainView {
            id: main
            
            anchors.fill: parent
            anchors.margins: fs.innerPadding
          }
        }

        Keys.onPressed: event => {
            if (event.key == Qt.Key_Escape) {
                root.visible = false;
            }
        }
    }

    Component.onCompleted: {
        // Reassign mainItem once the content bindings have been evaluated so
        // PlasmaCore.Dialog resyncs to the final content size.
        mainItem = null;
        mainItem = fs;

        kicker.reset.connect(reset);
       // windowSystem.hidden.connect(reset);
        rootModel.refresh();
    }
}
