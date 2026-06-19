export class AppRoutes {
  static readonly STATIONS: string = 'stations'
  static readonly STATION_DETAIL: string = 'station_detail'
  static readonly LINES: string = 'lines'
  static readonly LINE_DETAIL: string = 'line_detail'
  static readonly TRAINS: string = 'trains'
  static readonly TRAIN_DETAIL: string = 'train_detail'
  static readonly TERMS: string = 'terms'
  static readonly TRIPS: string = 'trips'
  static readonly ADD_TRIP: string = 'add_trip'
  static readonly TRIP_DETAIL: string = 'trip_detail'
  static readonly FAVORITES: string = 'favorites'
  static readonly SETTINGS: string = 'settings'
  static readonly ABOUT: string = 'about'

  static path(name: string, id: string = ''): NavPathInfo {
    return new NavPathInfo(name, new IdRouteParam(id))
  }
}

export class IdRouteParam {
  id: string

  constructor(id: string = '') {
    this.id = id
  }
}
