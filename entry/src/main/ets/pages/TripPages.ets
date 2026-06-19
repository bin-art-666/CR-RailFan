import { promptAction } from '@kit.ArkUI'
import { EmptyView, SearchBox } from '../components/CommonComponents'
import { AppRoutes, IdRouteParam } from '../constants/AppRoutes'
import { RailwayLine, Station, TrainModel, TripRecord, TripRecordInput } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens, themeRadius } from '../model/ThemeModels'
import { CatalogService } from '../service/CatalogService'
import { DatabaseService } from '../service/DatabaseService'
import { TrainNoUtil } from '../utils/TrainNoUtil'

@Component
export struct TripListPage {
  pathStack: NavPathStack = new NavPathStack()
  @StorageLink('dataRevision') dataRevision: number = 0
  @State trips: TripRecord[] = []
  @State keyword: string = ''

  private theme: AppTheme = CLASSIC_THEME

  async aboutToAppear(): Promise<void> {
    this.trips = await DatabaseService.getTrips()
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        SearchBox({ value: $keyword, placeholder: '搜索车次、车站或日期', theme: this.theme })
        Button('＋ 新增记录').width('100%').backgroundColor(this.theme.primaryColor)
          .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.ADD_TRIP)))
        if (this.trips.length === 0) {
          EmptyView({ theme: this.theme })
        } else {
          List({ space: 10 }) {
            ForEach(this.trips.filter(trip =>
              `${trip.trainNo}${trip.date}${CatalogService.getStation(trip.fromStationId)?.name}${CatalogService.getStation(trip.toStationId)?.name}`.includes(this.keyword)),
            (trip: TripRecord) => {
              ListItem() {
                Row() {
                  Column({ space: 6 }) {
                    Text(`${trip.trainNo} · ${TrainNoUtil.describe(trip.trainNo)}`)
                      .fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
                    Text(`${CatalogService.getStation(trip.fromStationId)?.name} → ${CatalogService.getStation(trip.toStationId)?.name}`)
                      .fontSize(13).fontColor(this.theme.textSecondaryColor)
                    Text(`${trip.date} · ${Math.round(trip.distance)} km`)
                      .fontSize(12).fontColor(this.theme.textSecondaryColor)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                  Text('›').fontSize(24).fontColor(this.theme.primaryColor)
                }
                .padding(16)
                .backgroundColor(this.theme.surfaceColor)
                .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
                .border({ width: 1, color: GlassTokens.strokeSoft })
                .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
                .borderRadius(themeRadius(this.theme))
                .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.TRIP_DETAIL, trip.id)))
              }
            }, (trip: TripRecord) => trip.id)
          }
          .layoutWeight(1)
        }
      }
      .padding(16).backgroundColor(this.theme.backgroundColor)
    }
    .title('乘车记录')
  }
}

@Component
export struct AddTripPage {
  pathStack: NavPathStack = new NavPathStack()
  @State date: string = new Date().toISOString().substring(0, 10)
  @State trainNo: string = ''
  @State fromIndex: number = 0
  @State toIndex: number = 1
  @State lineIndex: number = 0
  @State trainIndex: number = 0
  @State seatType: string = '二等座'
  @State distance: string = '0'
  @State price: string = '0'
  @State rating: string = '5'
  @State note: string = ''
  @State saving: boolean = false

  private theme: AppTheme = CLASSIC_THEME

  private stationOptions(): SelectOption[] {
    return CatalogService.getStations().map((station: Station): SelectOption => {
      return { value: station.name }
    })
  }

  private lineOptions(): SelectOption[] {
    const options: SelectOption[] = [{ value: '暂不选择' }]
    CatalogService.getLines().forEach((line: RailwayLine) => options.push({ value: line.name }))
    return options
  }

  private trainOptions(): SelectOption[] {
    const options: SelectOption[] = [{ value: '暂不选择' }]
    CatalogService.getTrainModels().forEach((train: TrainModel) => options.push({ value: train.name }))
    return options
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 12 }) {
          TextInput({ text: this.date, placeholder: '日期 YYYY-MM-DD' }).onChange(value => this.date = value)
          TextInput({ text: this.trainNo, placeholder: '车次，例如 G1234' })
            .onChange(value => this.trainNo = value)
          Text(`车次类型：${TrainNoUtil.describe(this.trainNo)}`).fontColor(this.theme.textSecondaryColor)
          Text('出发站').fontColor(this.theme.textPrimaryColor)
          Select(this.stationOptions())
            .selected(this.fromIndex).onSelect((index: number) => this.fromIndex = index)
          Text('到达站').fontColor(this.theme.textPrimaryColor)
          Select(this.stationOptions())
            .selected(this.toIndex).onSelect((index: number) => this.toIndex = index)
          Text('线路').fontColor(this.theme.textPrimaryColor)
          Select(this.lineOptions())
            .selected(this.lineIndex).onSelect((index: number) => this.lineIndex = index)
          Text('车型').fontColor(this.theme.textPrimaryColor)
          Select(this.trainOptions())
            .selected(this.trainIndex).onSelect((index: number) => this.trainIndex = index)
          TextInput({ text: this.seatType, placeholder: '席别' }).onChange(value => this.seatType = value)
          TextInput({ text: this.distance, placeholder: '里程 km' })
            .type(InputType.Number).onChange(value => this.distance = value)
          TextInput({ text: this.price, placeholder: '票价' })
            .type(InputType.Number).onChange(value => this.price = value)
          TextInput({ text: this.rating, placeholder: '评分 0-5' })
            .type(InputType.Number).onChange(value => this.rating = value)
          TextArea({ text: this.note, placeholder: '备注' }).onChange(value => this.note = value)
          Button(this.saving ? '保存中…' : '保存记录')
            .enabled(!this.saving).width('100%').height(48)
            .backgroundColor(this.theme.primaryColor)
            .onClick(async () => {
              this.saving = true
              try {
                const stations = CatalogService.getStations()
                const lines = CatalogService.getLines()
                const trains = CatalogService.getTrainModels()
                const input: TripRecordInput = {
                  date: this.date,
                  trainNo: this.trainNo,
                  fromStationId: stations[this.fromIndex].id,
                  toStationId: stations[this.toIndex].id,
                  railwayLineId: this.lineIndex === 0 ? '' : lines[this.lineIndex - 1].id,
                  trainModelId: this.trainIndex === 0 ? '' : trains[this.trainIndex - 1].id,
                  seatType: this.seatType,
                  distance: Number(this.distance),
                  price: Number(this.price),
                  rating: Number(this.rating),
                  note: this.note
                }
                await DatabaseService.createTrip(input)
                promptAction.showToast({ message: '乘车记录已保存' })
                this.pathStack.pop()
              } catch (error) {
                promptAction.showToast({ message: String(error) })
              } finally {
                this.saving = false
              }
            })
        }
        .padding(16)
      }
      .backgroundColor(this.theme.backgroundColor)
    }
    .title('新增乘车记录')
  }
}

@Component
export struct TripDetailPage {
  pathStack: NavPathStack = new NavPathStack()
  param: IdRouteParam = new IdRouteParam()
  @State trip: TripRecord | undefined = undefined

  private theme: AppTheme = CLASSIC_THEME

  async aboutToAppear(): Promise<void> {
    this.trip = await DatabaseService.getTrip(this.param.id)
  }

  build() {
    NavDestination() {
      if (this.trip) {
        Scroll() {
          Column({ space: 14 }) {
            Text(this.trip?.trainNo ?? '').fontSize(30).fontWeight(FontWeight.Bold)
              .fontColor(this.theme.textPrimaryColor)
            Text(TrainNoUtil.describe(this.trip?.trainNo ?? '')).fontColor(this.theme.primaryColor)
            Text(`${CatalogService.getStation(this.trip?.fromStationId ?? '')?.name} → ${CatalogService.getStation(this.trip?.toStationId ?? '')?.name}`)
              .fontSize(20).fontColor(this.theme.textPrimaryColor)
            Text(`日期：${this.trip?.date}`).fontColor(this.theme.textSecondaryColor)
            Text(`线路：${CatalogService.getLine(this.trip?.railwayLineId ?? '')?.name ?? '未填写'}`)
              .fontColor(this.theme.textSecondaryColor)
            Text(`车型：${CatalogService.getTrainModel(this.trip?.trainModelId ?? '')?.name ?? '未填写'}`)
              .fontColor(this.theme.textSecondaryColor)
            Text(`席别：${this.trip?.seatType || '未填写'} · 里程：${this.trip?.distance} km · 评分：${this.trip?.rating}`)
              .fontColor(this.theme.textSecondaryColor)
            Text(this.trip?.note || '没有备注').fontColor(this.theme.textPrimaryColor)
            Button('删除记录').backgroundColor('#B3261E').width('100%')
              .onClick(() => {
                AlertDialog.show({
                  title: '删除乘车记录？',
                  message: '记录会被删除，但自动形成的车站打卡和线路足迹会保留。',
                  primaryButton: {
                    value: '取消',
                    action: () => {}
                  },
                  secondaryButton: {
                    value: '删除',
                    fontColor: '#B3261E',
                    action: async () => {
                      await DatabaseService.deleteTrip(this.param.id)
                      this.pathStack.pop()
                    }
                  }
                })
              })
          }
          .alignItems(HorizontalAlign.Start).padding(20)
        }
      } else {
        EmptyView({ title: '记录不存在', description: '该记录可能已被删除', theme: this.theme })
      }
    }
    .title('旅程详情')
  }
}
