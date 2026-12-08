/*****************************************************************************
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

import QtQuick 2.12
import QtQuick.Controls 2.15

import QtQuick.Layouts 1.0

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents

import org.kde.kirigami as Kirigami

import org.kde.draganddrop 2.0


Item {
  id: allApps

  property QtObject allAppsModel: rootModel.modelForRow(2)

  property bool showItemsInGrid: plasmoid.configuration.showItemsInGrid

  property Component preferredAppsViewComponent: showItemsInGrid ? applicationsGridViewComponent : applicationsListViewComponent

  property alias viewItem: appViewLoader.item

  // Index of the currently displayed category inside appsCategoriesList.
  property int currentStateIndex: 0
  property bool categoryInitialised: false

  readonly property var currentCategory: appsCategoriesList.length > 0
      ? appsCategoriesList[clampCategoryIndex(currentStateIndex)]
      : null

  readonly property var appsCategoriesList: {
    var categories = [];
    for (var i = 2; i < rootModel.count; i++) {
      var categoryName = rootModel.data(rootModel.index(i, 0), Qt.DisplayRole);
      var categoryIcon = rootModel.data(rootModel.index(i, 0), Qt.DecorationRole);

      // Row 2 is the model that holds every application. RootModel doesn't
      // give it a display name, which used to leave an empty category at the
      // beginning of the old category cycle. Give it a sensible label instead
      // of dropping it, so "All Applications" keeps working as default page.
      if (i === 2) {
        if (!categoryName) {
          categoryName = i18n("All Applications");
        }
        if (!categoryIcon) {
          categoryIcon = "applications-all";
        }
      }

      // Ignore any other unnamed category instead of showing a blank entry.
      if (!categoryName) {
        continue;
      }

      categories.push({
        name: categoryName,
        index: i,
        icon: categoryIcon
      });
    }
    return categories;
  }

  function clampCategoryIndex(index) {
    if (appsCategoriesList.length === 0) {
      return 0;
    }
    return Math.max(0, Math.min(index, appsCategoriesList.length - 1));
  }

  function updateModels() {
    allApps.allAppsModel = rootModel.modelForRow(2)
  }

  function updateShowedModel(index){
    if (!viewItem) {
      return;
    }
    viewItem.model = rootModel.modelForRow(index);
    viewItem.currentIndex = 0;
  }

  function setCurrentCategory(index) {
    if (appsCategoriesList.length === 0) {
      return;
    }
    currentStateIndex = clampCategoryIndex(index);
    updateShowedModel(appsCategoriesList[currentStateIndex].index);
  }

  function incrementCurrentStateIndex() {
    setCurrentCategory(currentStateIndex + 1);
  }

  function decrementCurrentStateIndex() {
    setCurrentCategory(currentStateIndex - 1);
  }

  function resetCurrentStateIndex() {
    setCurrentCategory(plasmoid.configuration.defaultPage);
  }

  function getCurrentCategory(){
    return currentCategory;
  }

  function reset(){
    setCurrentCategory(plasmoid.configuration.defaultPage);
    categoryInitialised = appsCategoriesList.length > 0;
  }

  onAppsCategoriesListChanged: {
    if (appsCategoriesList.length > 0) {
      if (!categoryInitialised) {
        currentStateIndex = clampCategoryIndex(plasmoid.configuration.defaultPage);
        categoryInitialised = true;
      } else {
        currentStateIndex = clampCategoryIndex(currentStateIndex);
      }
      updateShowedModel(appsCategoriesList[currentStateIndex].index);
    }
  }

  Component.onCompleted: reset()

  Connections {
      target: root
      function onVisibleChanged() {
        if (root.visible) {
          reset();
        }
      }
  }

  Loader {
    id: appViewLoader
    // Explicitly set the size of the
    // Loader to the parent item's size
    anchors.fill: parent
    sourceComponent: preferredAppsViewComponent
    active: true

    onLoaded: allApps.reset()
  }

  Component {
    id: applicationsListViewComponent
    AppListView {
      id: appList

      anchors.fill: parent
      showSectionSeparator: false
      model: allAppsModel
    }
  }

  Component {
    id: applicationsGridViewComponent

    AppGridView {
      id: grid
      anchors.fill: parent
      model: allAppsModel
    }
  }
}
