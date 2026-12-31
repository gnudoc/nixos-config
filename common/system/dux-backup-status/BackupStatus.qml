// Bar widget: the age of the last successful backup, coloured by how stale
// it is. It replaces waybar's custom/backup module. common/system/dux.nix
// puts the store path of backup.nix's statusScript in place of
// @backupStatus@; that script prints {"text", "tooltip", "class"} as JSON.
import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
  id: root

  property string ageText: "…"
  property string detailText: "checking..."
  property string backupClass: "critical"

  readonly property color classColor: {
    switch (backupClass) {
    case "good":
      return Theme.success;
    case "warning":
      return Theme.warning;
    default:
      return Theme.error;
    }
  }

  function refresh() {
    Proc.runCommand("backupStatus.refresh", ["@backupStatus@"], (output, exitCode) => {
      try {
        const status = JSON.parse(output);
        root.ageText = status.text;
        root.detailText = status.tooltip;
        root.backupClass = status["class"];
      } catch (e) {
        root.ageText = "?";
        root.detailText = "backup-status failed (exit code " + exitCode + ")";
        root.backupClass = "critical";
      }
    }, 0);
  }

  Timer {
    interval: 10 * 60 * 1000
    running: root.surfaceLive
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  horizontalBarPill: Component {
    Row {
      spacing: Theme.spacingXS
      DIcon {
        name: "backup"
        size: root.iconSize
        color: root.classColor
        anchors.verticalCenter: parent.verticalCenter
      }
      StyledText {
        text: root.ageText
        color: root.classColor
        font.pixelSize: root.textSize
        anchors.verticalCenter: parent.verticalCenter
      }
    }
  }

  verticalBarPill: Component {
    DIcon {
      name: "backup"
      size: root.iconSize
      color: root.classColor
    }
  }

  popoutWidth: 360
  popoutHeight: Theme.listItemHeight * 2
  popoutContent: Component {
    PopoutComponent {
      headerText: "Backup"
      detailsText: root.detailText
    }
  }
}