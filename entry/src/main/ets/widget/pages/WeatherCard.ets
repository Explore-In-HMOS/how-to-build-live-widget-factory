let weatherStorage = new LocalStorage();

@Entry(weatherStorage)
@Component
struct WeatherCard {
  @LocalStorageProp('city') city: string = 'Istanbul';
  @LocalStorageProp('temp') temp: string = '22°C';
  @LocalStorageProp('condition') condition: string = 'Sunny';
  @LocalStorageProp('humidity') humidity: string = '55%';
  @LocalStorageProp('updatedAt') updatedAt: string = '--:--';
  @LocalStorageProp('formDimension') formDimension: number = 3;

  private isSmallSize(): boolean {
    return this.formDimension === 1 || // 1*2
      this.formDimension === 2 || // 2*2
      this.formDimension === 6; // 1*1
  }

  @Builder
  SmallLayout() {
    Column() {
      Text(this.temp)
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  FullLayout() {
    Column() {
      Row() {
        Text(this.city)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 8 })

      Text(this.temp)
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 4 })

      Text(this.condition)
        .fontSize(12)
        .fontColor($r('app.color.text_condition'))
        .margin({ top: 2 })

      Row() {
        Text('💧')
          .fontSize(11)
        Text(this.humidity)
          .fontSize(11)
          .fontColor($r('app.color.text_humidity'))
          .margin({ left: 2 })
      }
      .margin({ top: 4 })

      Row() {
        Text(this.updatedAt)
          .fontSize(10)
          .fontColor($r('app.color.text_time'))

        Text('↻')
          .fontSize(14)
          .fontColor($r('app.color.text_link'))
          .margin({ left: 8 })
          .onClick(() => {
            postCardAction(this, {
              action: 'message',
              params: {
                action: 'changeCity',
                city: this.city
              }
            });
          })
      }
      .margin({ top: 6, bottom: 8 })
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      if (this.isSmallSize()) {
        this.SmallLayout()
      } else {
        this.FullLayout()
      }
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 135,
      colors: [
        [$r('app.color.widget_gradient_start'), 0.0],
        [$r('app.color.widget_gradient_mid'), 0.5],
        [$r('app.color.widget_gradient_end'), 1.0]
      ]
    })
    .borderRadius(16)
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { targetPage: 'main' }
      });
    })
  }
}
