// notification server plus read and clear state for the menu
pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
  id: root

  readonly property alias server: notificationServer

  property var readIds: []
  property int readRevision: 0
  property bool dnd: false

  function toggleDnd() {
    root.dnd = !root.dnd
  }

  readonly property int notificationCount: notificationServer.trackedNotifications.values.length

  readonly property int unreadCount: {
    var r = readRevision
    var seen = readIds
    var values = notificationServer.trackedNotifications.values
    var count = 0
    for (var i = 0; i < values.length; i++)
      if (seen.indexOf(values[i].id) === -1) count++
    return count
  }

  NotificationServer {
    id: notificationServer
    keepOnReload: true
  }

  Connections {
    target: notificationServer

    function onNotification(notification) {
      if (root.dnd) notification.tracked = false
    }
  }

  function isRead(id) {
    return readIds.indexOf(id) !== -1
  }

  function markRead(notification) {
    if (!notification || readIds.indexOf(notification.id) !== -1) return
    readIds = readIds.concat([notification.id])
    readRevision++
  }

  function markAllRead() {
    var values = notificationServer.trackedNotifications.values
    var changed = false
    for (var i = 0; i < values.length; i++) {
      if (readIds.indexOf(values[i].id) === -1) {
        readIds = readIds.concat([values[i].id])
        changed = true
      }
    }
    if (changed) readRevision++
  }

  function clear(notification) {
    if (!notification) return
    var idIndex = readIds.indexOf(notification.id)
    if (idIndex !== -1) {
      var next = readIds.slice()
      next.splice(idIndex, 1)
      readIds = next
      readRevision++
    }
    notification.dismiss()
  }

  function clearAll() {
    var values = notificationServer.trackedNotifications.values.slice()
    for (var i = 0; i < values.length; i++)
      values[i].dismiss()
    readIds = []
    readRevision++
  }
}
