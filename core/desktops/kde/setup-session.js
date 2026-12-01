const screens = new Set(desktopsForActivity(currentActivity())
    .map(desktop => desktop.screen)
    .filter(screen => screen >= 0));

if (screenCount > 0 && screens.size === screenCount) {
    for (const desktop of desktops()) {
        desktop.wallpaperPlugin = "org.kde.image";
        desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
        desktop.writeConfig("Image", noirWallpaper);
        if (desktop.readConfig("Image", "") !== noirWallpaper) {
            throw new Error("O Plasma não aceitou a imagem no desktop " + desktop.id);
        }
    }

    for (const panel of panels()) {
        for (const widget of panel.widgets("org.kde.plasma.icontasks")) {
            widget.currentConfigGroup = ["General"];
            const launchers = widget.readConfig("launchers", []);
            const legacy = "applications:idea.desktop";
            if (!launchers.includes(legacy) || legacy === noirIdeaLauncher) {
                continue;
            }
            let hasReplacement = launchers.includes(noirIdeaLauncher);
            const migrated = [];
            for (const launcher of launchers) {
                if (launcher !== legacy) {
                    migrated.push(launcher);
                } else if (!hasReplacement) {
                    migrated.push(noirIdeaLauncher);
                    hasReplacement = true;
                }
            }
            widget.writeConfig("launchers", migrated);
            if (widget.readConfig("launchers", []).includes(legacy)) {
                throw new Error("O Plasma não aceitou a migração do dock " + widget.id);
            }
        }
    }

    print("noir-screens " + Array.from(screens).join(" "));
}
