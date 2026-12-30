// The applications at the bottom of the screen, for the desktop `ada`. hale-design loads and removes it.
const dock = new Panel("org.halelinux.dock");
dock.location = "bottom";
dock.height = 92;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "none";
dock.floating = false;
