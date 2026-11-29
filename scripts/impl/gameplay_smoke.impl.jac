impl still_lying(fallen: Mortality, app: App) -> bool {
    return fallen in [app.player ->:HasMortality:->][?:Mortality];
}
