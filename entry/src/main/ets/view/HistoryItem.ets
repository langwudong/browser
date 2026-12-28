import webview from '@ohos.web.webview'
import History from '../common/bean/History'

@Component
export default struct HistoryItem {
  history: History = new History("", "", "")
  swipedHistories: Set<History> = new Set<History>()
  @State deleteIcon: Resource = $r("app.media.trash_icon")
  @State showDeleteIcon: boolean = false

  @Consume("pagesDialogShowed") isClicked: boolean
  @Consume("webIsSearched") isSearched: boolean
  @Consume webviewController: webview.WebviewController

  aboutToAppear(): void {
    this.showDeleteIcon = this.swipedHistories.has(this.history)
  }

  build() {
    Row() {
      Button({ type: ButtonType.Normal }) {
        Column() {
          Text(this.history.title === ""? this.history.url : this.history.title)
            .width("100%")
            .margin({ top: 5 })
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Start)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
          Text(this.history.url)
            .width("100%")
            .margin({ top: 5 })
            .fontSize(10)
            .textAlign(TextAlign.Start)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
        }
        .padding({ left: 15, right: 15 })
        .margin({ bottom: 5 })
      }
      .margin({ left: 15, right: 15, bottom: 2 })
      .borderRadius("40px")
      .backgroundColor(Color.White)
      .shadow({ radius: 5, color: Color.Gray })
      .layoutWeight(1)
      .onClick(() => {
        this.isClicked = ! this.isClicked
        this.isSearched = true
        this.webviewController.loadUrl(this.history.url)
      })

      if (this.showDeleteIcon) {
        Button({ type: ButtonType.Circle }) {
          Image(this.deleteIcon)
            .width(20)
            .height(20)
            .fillColor("#E62E31")
        }
        .height(30)
        .width(30)
        .margin({ right: 15 })
        .backgroundColor("#00000000")
        .onClick(() => {
          console.log('删除项目:', this.history.title)
        })
      }
    }
    .justifyContent(FlexAlign.SpaceBetween)
    .width('100%')
    .offset({ x: this.showDeleteIcon ? -80 : 0 })
    .gesture(
      SwipeGesture({
        direction: SwipeDirection.Horizontal,
      })
      .onAction((event: GestureEvent) => {
        if (event.offsetX < -30) {
          // 向左滑动显示删除按钮
          this.swipedHistories.add(this.history)
          this.showDeleteIcon = true
        } else if (event.offsetX > 30) {
          // 向右滑动隐藏删除按钮
          this.swipedHistories.delete(this.history)
          this.showDeleteIcon = false
        }
      })
    )
  }
}
