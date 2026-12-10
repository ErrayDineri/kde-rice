// Bring the most recently used Dolphin window to the front (used by ~/.local/bin/dolphin).
const order = workspace.stackingOrder;
for (let i = order.length - 1; i >= 0; i--) {
    const w = order[i];
    if (w.resourceClass === "org.kde.dolphin" || w.resourceClass === "dolphin") {
        if (w.minimized) w.minimized = false;
        if (w.desktops && w.desktops.length && !w.onAllDesktops) workspace.currentDesktop = w.desktops[0];
        workspace.activeWindow = w;
        break;
    }
}
