// 出生日期选择器（HAR）对外入口
export { BirthYearField } from './src/main/ets/components/BirthYearField';
export { BirthMonthField } from './src/main/ets/components/BirthMonthField';

// 兼容原项目命名，便于从 ProfileBirthYearField / ProfileBirthMonthField 平滑替换
export { BirthYearField as ProfileBirthYearField } from './src/main/ets/components/BirthYearField';
export { BirthMonthField as ProfileBirthMonthField } from './src/main/ets/components/BirthMonthField';

export { BirthDateScene } from './src/main/ets/components/BirthDateStyles';
export {
  BDP_YEAR_PROVIDER_KEY,
  BDP_MONTH_PROVIDER_KEY,
  BIRTH_MIN_YEAR
} from './src/main/ets/components/BirthDateStyles';
