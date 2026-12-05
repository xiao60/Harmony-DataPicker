import { ComponentContent, UIContext } from '@kit.ArkUI';
import {
  BDP_INPUT_BORDER,
  BDP_INPUT_DISABLED_BACKGROUND,
  BDP_INPUT_DISABLED_BORDER,
  BDP_MONTH_OPTION_ACTIVE_SIZE,
  BDP_MONTH_OPTION_SIZE,
  BDP_MONTH_PROVIDER_KEY,
  BDP_PRIMARY,
  BDP_DIALOG_SURFACE,
  BDP_REGISTRATION_INPUT_BORDER,
  BDP_REGISTRATION_TEXT_MUTED,
  BDP_TEXT,
  BDP_TEXT_MUTED,
  BirthDateScene,
  DismissAction,
  trimFieldValue
} from './BirthDateStyles';

interface BirthMonthDialogParam {
  title: ResourceStr | string
  confirmText: ResourceStr | string
  cancelText: ResourceStr | string
  monthSuffix: ResourceStr | string
  initialMonth: number
  onConfirm: (value: string) => void
  uiContext?: UIContext
  componentContent?: ComponentContent<BirthMonthDialogParam>
}

function formatBirthMonthValue(value?: string): string {
  const trimmedValue: string = trimFieldValue(value);
  const month: number = Number(trimmedValue);
  if (Number.isFinite(month) && month >= 1 && month <= 12) {
    return `${month}`.padStart(2, '0');
  }
  return trimmedValue;
}

function resolveBirthMonthInitialValue(value?: string): number {
  const month: number = Number(trimFieldValue(value));
  if (Number.isFinite(month) && month >= 1 && month <= 12) {
    return month;
  }
  return new Date().getMonth() + 1;
}

@Builder
function birthMonthDialogBuilder(param: BirthMonthDialogParam) {
  BirthMonthDialog({
    title: param.title,
    confirmText: param.confirmText,
    cancelText: param.cancelText,
    monthSuffix: param.monthSuffix,
    initialMonth: param.initialMonth,
    onConfirm: (value: string) => {
      const ctx = param.uiContext;
      if (ctx && param.componentContent) {
        ctx.getPromptAction().closeCustomDialog(param.componentContent).catch(() => {
        });
      }
      param.onConfirm(value);
    },
    onCancel: () => {
      const ctx = param.uiContext;
      if (ctx && param.componentContent) {
        ctx.getPromptAction().closeCustomDialog(param.componentContent).catch(() => {
        });
      }
    }
  })
}

@ComponentV2
struct BirthMonthDialog {
  @Param title: ResourceStr | string = '';
  @Param confirmText: ResourceStr | string = '';
  @Param cancelText: ResourceStr | string = '';
  @Param monthSuffix: ResourceStr | string = '';
  @Param initialMonth: number = 1;
  @Param onConfirm: (value: string) => void = () => {};
  @Param onCancel: () => void = () => {};

  @Local selectedMonth: number = 1;

  aboutToAppear(): void {
    this.selectedMonth = this.initialMonth;
  }

  @Builder
  private MonthOption(month: number) {
    Stack({ alignContent: Alignment.Center }) {
      if (month === this.selectedMonth) {
        Column()
          .width(BDP_MONTH_OPTION_ACTIVE_SIZE)
          .height(BDP_MONTH_OPTION_ACTIVE_SIZE)
          .borderRadius(BDP_MONTH_OPTION_ACTIVE_SIZE / 2)
          .backgroundColor(BDP_PRIMARY);
      }

      Text() {
        Span(`${month}`);
        Span(this.monthSuffix);
      }
      .fontSize(16)
      .fontColor(month === this.selectedMonth ? Color.White : Color.Black)
      .fontWeight(month === this.selectedMonth ? FontWeight.Medium : FontWeight.Regular);
    }
    .width(BDP_MONTH_OPTION_SIZE)
    .height(BDP_MONTH_OPTION_SIZE)
    .onClick(() => {
      this.selectedMonth = month;
    });
  }

  @Builder
  private DialogActions() {
    Row({ space: 24 }) {
      Text(this.cancelText)
        .fontSize(16)
        .fontColor(BDP_PRIMARY)
        .fontWeight(FontWeight.Medium)
        .onClick(() => {
          this.onCancel();
        });

      Text(this.confirmText)
        .fontSize(16)
        .fontColor(BDP_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .onClick(() => {
          this.onConfirm(`${this.selectedMonth}`);
        });
    }
    .width('100%')
    .padding({ left: 24, right: 24, bottom: 24, top: 8 })
    .justifyContent(FlexAlign.End);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .onClick(() => {
          this.onCancel();
        });

      Column() {
        Column({ space: 10 }) {
          Text(this.title)
            .fontSize(16)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium);

          Text() {
            Span(`${this.selectedMonth}`);
            Span(this.monthSuffix);
          }
          .fontSize(38)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .padding({ top: 22, bottom: 22 })
        .alignItems(HorizontalAlign.Center)
        .backgroundColor(BDP_PRIMARY);

        Column({ space: 4 }) {
          Row() {
            this.MonthOption(1);
            this.MonthOption(2);
            this.MonthOption(3);
            this.MonthOption(4);
          }
          .width('100%')
          .padding({ left: 10, right: 10 })
          .justifyContent(FlexAlign.SpaceEvenly);

          Row() {
            this.MonthOption(5);
            this.MonthOption(6);
            this.MonthOption(7);
            this.MonthOption(8);
          }
          .width('100%')
          .padding({ left: 10, right: 10 })
          .justifyContent(FlexAlign.SpaceEvenly);

          Row() {
            this.MonthOption(9);
            this.MonthOption(10);
            this.MonthOption(11);
            this.MonthOption(12);
          }
          .width('100%')
          .padding({ left: 10, right: 10 })
          .justifyContent(FlexAlign.SpaceEvenly);
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 });

        this.DialogActions();
      }
      .width('86%')
      .backgroundColor(BDP_DIALOG_SURFACE)
      .borderRadius(6)
      .clip(true)
      .onClick(() => {});
    }
    .width('100%')
    .height('100%')
  }
}

/**
 * 出生月份选择字段
 *
 * 使用方式：
 *   父页面   @Provider('profileBirthMonthFieldValue') birthMonth: string = '';
 *   页面中   BirthMonthField({ scene: 'profile' })
 *
 * 可选参数：
 *   placeholder  占位符，不传则按 scene 自动选择
 *   title        弹窗标题，不传则使用内置多语言文案
 *   monthSuffix  月份后缀（如 "月"），不传则使用内置多语言文案
 */
@ComponentV2
export struct BirthMonthField {
  @Consumer(BDP_MONTH_PROVIDER_KEY) value: string = '';
  @Param isLoading: boolean = false;
  @Param lockWhenFilled: boolean = true;
  @Param scene: BirthDateScene = 'profile';
  @Param placeholder: ResourceStr | string = '';
  @Param title: ResourceStr | string = '';
  @Param monthSuffix: ResourceStr | string = '';
  @Event onValueChange: (value: string) => void = () => {};

  private isRegistrationScene(): boolean {
    return this.scene === 'registration';
  }

  private getPlaceholder(): ResourceStr | string {
    if (this.placeholder !== '') {
      return this.placeholder;
    }
    if (this.isRegistrationScene()) {
      return $r('app.string.bdp_signup_month_format');
    }
    return $r('app.string.bdp_profile_month_placeholder');
  }

  private getDialogTitle(): ResourceStr | string {
    if (this.title !== '') {
      return this.title;
    }
    return this.isRegistrationScene()
      ? $r('app.string.bdp_month_picker_title')
      : $r('app.string.bdp_profile_month_dialog_title');
  }

  private getConfirmText(): ResourceStr {
    return $r('app.string.bdp_confirm');
  }

  private getCancelText(): ResourceStr {
    return $r('app.string.bdp_cancel');
  }

  private getMonthSuffix(): ResourceStr | string {
    return this.monthSuffix !== '' ? this.monthSuffix : $r('app.string.bdp_month_suffix');
  }

  private isFieldEnabled(): boolean {
    return !this.isLoading && (!this.lockWhenFilled || trimFieldValue(this.value).length === 0);
  }

  private getDisplayValue(): ResourceStr | string {
    if (trimFieldValue(this.value).length === 0) {
      return this.getPlaceholder();
    }
    return formatBirthMonthValue(this.value);
  }

  private getTextColor(): string {
    if (trimFieldValue(this.value).length > 0) {
      return BDP_TEXT;
    }
    return this.isRegistrationScene() ? BDP_REGISTRATION_TEXT_MUTED : BDP_TEXT_MUTED;
  }

  private getBorderColor(): string {
    if (!this.isRegistrationScene() && !this.isFieldEnabled() && trimFieldValue(this.value).length > 0) {
      return BDP_INPUT_DISABLED_BORDER;
    }
    return this.isRegistrationScene() ? BDP_REGISTRATION_INPUT_BORDER : BDP_INPUT_BORDER;
  }

  private getBackgroundColor(): string | ResourceColor {
    if (!this.isRegistrationScene() && !this.isFieldEnabled() && trimFieldValue(this.value).length > 0) {
      return BDP_INPUT_DISABLED_BACKGROUND;
    }
    return Color.White;
  }

  private openMonthDialog(): void {
    if (!this.isFieldEnabled()) {
      return;
    }

    const uiContext = this.getUIContext();
    const param: BirthMonthDialogParam = {
      title: this.getDialogTitle(),
      confirmText: this.getConfirmText(),
      cancelText: this.getCancelText(),
      monthSuffix: this.getMonthSuffix(),
      initialMonth: resolveBirthMonthInitialValue(this.value),
      onConfirm: (selectedValue: string) => {
        this.value = formatBirthMonthValue(selectedValue);
        this.onValueChange(this.value);
      }
    };
    const node: ComponentContent<BirthMonthDialogParam> = new ComponentContent(
      uiContext,
      wrapBuilder(birthMonthDialogBuilder),
      param
    );
    param.componentContent = node;
    param.uiContext = uiContext;

    uiContext.getPromptAction().openCustomDialog(node, {
      autoCancel: false,
      maskColor: '#00000000',
      onWillDismiss: (_action: DismissAction) => {}
    }).catch(() => {
    });
  }

  build() {
    Row() {
      Text(this.getDisplayValue())
        .fontSize(16)
        .fontColor(this.getTextColor())
        .textAlign(TextAlign.Center)
        .width('100%');
    }
    .width('49%')
    .height(40)
    .backgroundColor(this.getBackgroundColor())
    .border({ width: 1, color: this.getBorderColor() })
    .borderRadius(5)
    .padding({ left: 0, right: 0 })
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .enabled(this.isFieldEnabled())
    .onClick(() => {
      this.openMonthDialog();
    });
  }
}
