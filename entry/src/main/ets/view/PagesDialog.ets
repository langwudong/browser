import History from '../common/bean/History'
import { HistoryGroup } from '../common/constants/CommonConstants'
import HistoryItem from './HistoryItem'

// 每次打开弹窗时生成快照，避免新记录插入后改变已渲染行的索引。
class HistoryDataSource<T extends Object> implements IDataSource {
  private items: T[]

  constructor(items: T[]) {
    this.items = items
  }

  totalCount(): number {
    return this.items.length
  }

  getData(index: number): T {
    return this.items[index]
  }

  registerDataChangeListener(_listener: DataChangeListener): void {}

  unregisterDataChangeListener(_listener: DataChangeListener): void {}
}

@CustomDialog
export default struct PagesDialog {
  @Consume("historyMap") historyMap: Map<string, History[]>
  @Consume("pagesDialogShowed") @Watch("onClicked") isClicked: boolean

  private historyGroups: HistoryDataSource<HistoryGroup> = new HistoryDataSource<HistoryGroup>([])
  private swipedHistories: Set<History> = new Set<History>()

  dialogController: CustomDialogController

  aboutToAppear(): void {
    const groups: HistoryGroup[] = []
    this.historyMap.forEach((histories: History[], date: string) => {
      groups.push({ date: date, histories: histories.slice() } as HistoryGroup)
    })
    this.historyGroups = new HistoryDataSource<HistoryGroup>(groups)
  }

  formatted(date: string) {
    const today = this.getFormattedDate(new Date())
    const yesterday = this.getFormattedDate(new Date(Date.now() - 24 * 60 * 60 * 1000))

    let displayText: string

    if (date === today) {
      displayText = "今天"
    } else if (date === yesterday) {
      displayText = "昨天"
    } else {
      // 格式化其他日期为年月日
      let dateParts = date.split("_")
      displayText = `${dateParts[0]}年${parseInt(dateParts[1])}月${parseInt(dateParts[2])}日`
    }

    return displayText
  }

  getFormattedDate(date: Date) {
    const year = date.getFullYear()
    // 月份从0开始，所以要 +1
    const month = date.getMonth() + 1
    const day = date.getDate()

    return `${year}_${month.toString().padStart(2, '0')}_${day.toString().padStart(2, '0')}`
  }

  onClicked() {
    this.dialogController.close()
  }

  @Builder ListGroupHeader(date: string) {
    Text(this.formatted(date))
      .fontSize(17)
      .fontColor("#45A5FF")
      .margin({ left: 20, top: 5, bottom: 5})
  }

  build() {
    Column() {
      Text("浏览记录")
        .fontSize(15)
        .margin({top: 20, bottom: 20})
      List() {
        LazyForEach(this.historyGroups, (group: HistoryGroup) => {
          ListItemGroup({header: this.ListGroupHeader(group.date)}) {
            LazyForEach(new HistoryDataSource<History>(group.histories), (history: History) => {
              ListItem() {
                HistoryItem({ history: history, swipedHistories: this.swipedHistories })
              }
            }, (_history: History, index: number) => `${group.date}_${index}`)
          }
        }, (group: HistoryGroup) => group.date)
      }
      // 合适的高度保证所有记录都能显示完整
      .height("90%")
      .width("100%")
      .backgroundColor("#00000000")
    }
    .width("100%")
    .height("100%")
  }
}