/**
 * 出生日期选择器 - 共享常量与类型
 */

/** 使用场景：profile 个人资料页 / registration 注册页 */
export type BirthDateScene = 'profile' | 'registration';

/** 年份范围 */
export const BIRTH_MIN_YEAR: number = 1900;

/** 主题色与输入框样式 */
export const BDP_PRIMARY: string = '#2A7EE1';
export const BDP_DIALOG_SURFACE: string = '#FFFFFF';
export const BDP_INPUT_BORDER: string = '#E5E7EB';
export const BDP_INPUT_DISABLED_BACKGROUND: string = '#EEEEEE';
export const BDP_INPUT_DISABLED_BORDER: string = '#E4DFF3';
export const BDP_REGISTRATION_INPUT_BORDER: string = '#C5C5C5';
export const BDP_TEXT: string = '#444444';
export const BDP_TEXT_MUTED: string = '#9B9B9B';
export const BDP_REGISTRATION_TEXT_MUTED: string = '#991A1A1A';

/** 月份宫格尺寸 */
export const BDP_MONTH_OPTION_SIZE: number = 68;
export const BDP_MONTH_OPTION_ACTIVE_SIZE: number = 62;

/** 父组件必须用 @Provider 提供同名 key，字段才能回写 */
export const BDP_YEAR_PROVIDER_KEY: string = 'profileBirthYearFieldValue';
export const BDP_MONTH_PROVIDER_KEY: string = 'profileBirthMonthFieldValue';

/** 弹窗关闭回调类型 */
export interface DismissAction {
  dismiss: () => void
}

/** 去除首尾空白 */
export function trimFieldValue(value?: string): string {
  return value?.trim() ?? '';
}
