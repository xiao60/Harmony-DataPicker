import { ComponentContent, UIContext } from '@kit.ArkUI';
import {
  BDP_INPUT_BORDER,
  BDP_INPUT_DISABLED_BACKGROUND,
  BDP_INPUT_DISABLED_BORDER,
  BDP_PRIMARY,
  BDP_DIALOG_SURFACE,
  BDP_REGISTRATION_INPUT_BORDER,
  BDP_REGISTRATION_TEXT_MUTED,
  BDP_TEXT,
  BDP_TEXT_MUTED,
  BDP_YEAR_PROVIDER_KEY,
  BIRTH_MIN_YEAR,
  BirthDateScene,
  DismissAction,
  trimFieldValue
} from './BirthDateStyles';

interface BirthYearDialogParam {
  title: ResourceStr | string
  confirmText: ResourceStr | string
  cancelText: ResourceStr | string
  minYear: number
  maxYear: number
  initialYear: string
  onConfirm: (value: string) => void
  uiContext?: UIContext
  componentContent?: ComponentContent<BirthYearDialogParam>
}

function buildBirthYearOptions(minYear: number, maxYear: number): string[] {
  const options: string[] = [];
  for (let year: number = minYear; year <= maxYear; year += 1) {
    options.push(`${year}`);
  }
  return options;
}

@Builder
function birthYearDialogBuilder(param: BirthYearDialogParam) {
  BirthYearDialog({
    title: param.title,
    confirmText: param.confirmText,
    cancelText: param.cancelText,
    minYear: param.minYear,
    maxYear: param.maxYear,
    initialYear: param.initialYear,
    onConfirm: (value: string) => {
      const ctx = param.uiContext;
      if (ctx && param.componentContent) {
        ctx.getPromptAction().closeCustomDialog(param.componentContent);
      }
      param.onConfirm(value);
    },
    onCancel: () => {
      const ctx = param.uiContext;
      if (ctx && param.componentContent) {
        ctx.getPromptAction().closeCustomDialog(param.componentContent);
      }
    }
  })
}

@ComponentV2
struct BirthYearDialog {
  @Param title: ResourceStr | string = '';
  @Param confirmText: ResourceStr | string = '';
  @Param cancelText: ResourceStr | string = '';
  @Param minYear: number = BIRTH_MIN_YEAR;
  @Param maxYear: number = new Date().getFullYear();
  @Param initialYear: string = '';
  @Param onConfirm: (value: string) => void = () => {};
  @Param onCancel: () => void = () => {};

  @Local selectedIndex: number = 0;
  private yearOptions: string[] = [];

  aboutToAppear(): void {
    this.yearOptions = buildBirthYearOptions(this.minYear, this.maxYear);
    const resolvedIndex: number = this.yearOptions.indexOf(this.initialYear);
    if (resolvedIndex >= 0) {
      this.selectedIndex = resolvedIndex;
      return;
    }

    const fallbackYear: number = Math.min(this.maxYear, Math.max(this.minYear, new Date().getFullYear() - 18));
    const fallbackIndex: number = this.yearOptions.indexOf(`${fallbackYear}`);
    this.selectedIndex = fallbackIndex >= 0 ? fallbackIndex : 0;
  }

  private getSelectedValue(): string {
    return this.yearOptions[this.selectedIndex] ?? '';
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
          this.onConfirm(this.getSelectedValue());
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

          Text(this.getSelectedValue())
            .fontSize(42)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .padding({ top: 22, bottom: 22 })
        .alignItems(HorizontalAlign.Center)
        .backgroundColor(BDP_PRIMARY);

        TextPicker({
          selected: this.selectedIndex,
          range: this.yearOptions
        })
          .width('100%')
          .height(280)
          .canLoop(false)
          .selectedTextStyle({ color: BDP_PRIMARY })
          .textStyle({ color: Color.Black })
          .padding({ left: 20, right: 20 })
          .onChange((_value: string | string[], index: number | number[]) => {
            this.selectedIndex = index as number;
          });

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
 * 出生年份选择字段
 *
 * 使用方式：
 *   父页面   @Provider('profileBirthYearFieldValue') birthYear: string = '';
 *   页面中   BirthYearField({ scene: 'profile' })
 *
 * 可选参数：
 *   placeholder  占位符，不传则按 scene 和系统语言自动选择
 *   title        弹窗标题，不传则使用内置多语言文案
 */
@ComponentV2
export struct BirthYearField {
  @Consumer(BDP_YEAR_PROVIDER_KEY) value: string = '';
  @Param isLoading: boolean = false;
  @Param lockWhenFilled: boolean = true;
  @Param scene: BirthDateScene = 'profile';
  @Param placeholder: ResourceStr | string = '';
  @Param title: ResourceStr | string = '';
  @Event onValueChange: (value: string) => void = () => {};

  private isRegistrationScene(): boolean {
    return this.scene === 'registration';
  }

  private getPlaceholder(): ResourceStr | string {
    if (this.placeholder !== '') {
      return this.placeholder;
    }
    if (this.isRegistrationScene()) {
      return $r('app.string.bdp_signup_year_format');
    }
    return $r('app.string.bdp_profile_year_placeholder');
  }

  private getDialogTitle(): ResourceStr | string {
    if (this.title !== '') {
      return this.title;
    }
    return this.isRegistrationScene()
      ? $r('app.string.bdp_year_picker_title')
      : $r('app.string.bdp_profile_year_dialog_title');
  }

  private getConfirmText(): ResourceStr {
    return $r('app.string.bdp_confirm');
  }

  private getCancelText(): ResourceStr {
    return $r('app.string.bdp_cancel');
  }

  private isFieldEnabled(): boolean {
    return !this.isLoading && (!this.lockWhenFilled || trimFieldValue(this.value).length === 0);
  }

  private getDisplayValue(): ResourceStr | string {
    return trimFieldValue(this.value).length > 0 ? this.value : this.getPlaceholder();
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

  private openYearDialog(): void {
    if (!this.isFieldEnabled()) {
      return;
    }

    const uiContext = this.getUIContext();
    const param: BirthYearDialogParam = {
      title: this.getDialogTitle(),
      confirmText: this.getConfirmText(),
      cancelText: this.getCancelText(),
      minYear: BIRTH_MIN_YEAR,
      maxYear: new Date().getFullYear(),
      initialYear: trimFieldValue(this.value),
      onConfirm: (selectedValue: string) => {
        this.value = selectedValue;
        this.onValueChange(selectedValue);
      }
    };
    const node: ComponentContent<BirthYearDialogParam> = new ComponentContent(
      uiContext,
      wrapBuilder(birthYearDialogBuilder),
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
      this.openYearDialog();
    });
  }
}
