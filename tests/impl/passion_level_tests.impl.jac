impl passion_assets -> str {
    if not os.getenv("QP_SLOW_TESTS", "") {
        return "";
    }
    assets = os.getenv("QP_ASSETS") or (os.getenv("HOME", "") + "/quake-assets");
    return assets if os.path.exists(assets + "/id1") else "";
}
