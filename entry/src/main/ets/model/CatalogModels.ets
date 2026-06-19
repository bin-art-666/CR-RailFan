export interface CatalogIndexEntry {
  id: string
  file: string
  order: number
  enabled: boolean
}

export interface CatalogIndex {
  version: number
  entries: CatalogIndexEntry[]
}

export interface MapPoint {
  x: number
  y: number
}

export interface Station {
  id: string
  name: string
  province: string
  city: string
  type: string
  level: string
  lineIds: string[]
  description: string
  x: number
  y: number
}

export interface StationFile {
  id: string
  name: string
  province: string
  city: string
  type: string
  level: string
  lines: string[]
  description: string
  x: number
  y: number
}

export interface RailwayLine {
  id: string
  name: string
  type: string
  startStationId: string
  endStationId: string
  speed: number
  length: number
  provinces: string[]
  stationIds: string[]
  points: MapPoint[]
  description: string
}

export interface TrainModel {
  id: string
  name: string
  category: string
  maxSpeed: number
  manufacturer: string
  description: string
  tags: string[]
}

export interface RailwayTerm {
  id: string
  title: string
  category: string
  description: string
}

export interface Article {
  id: string
  title: string
  category: string
  summary: string
  content: string
}

export interface TripRecord {
  id: string
  date: string
  trainNo: string
  fromStationId: string
  toStationId: string
  railwayLineId: string
  trainModelId: string
  seatType: string
  distance: number
  price: number
  rating: number
  note: string
  createTime: string
}

export interface TripRecordInput {
  date: string
  trainNo: string
  fromStationId: string
  toStationId: string
  railwayLineId: string
  trainModelId: string
  seatType: string
  distance: number
  price: number
  rating: number
  note: string
}

export interface UserStatistics {
  tripCount: number
  totalDistance: number
  visitedStationCount: number
  visitedLineCount: number
  favoriteCount: number
}

export interface HuaweiUser {
  openId: string
  nickName: string
  avatarUri: string
}
