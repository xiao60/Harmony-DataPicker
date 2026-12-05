# 更新日志

本项目的所有重要变更都会记录在此文件中，格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [1.0.0] - 2026-12-05

### 新增

- `BirthYearField`：出生年份选择字段，内置 TextPicker 滚轮弹窗，年份范围 1900 ～ 当前年。
- `BirthMonthField`：出生月份选择字段，内置 12 宫格弹窗。
- 兼容导出 `ProfileBirthYearField` / `ProfileBirthMonthField`，便于从原项目平滑迁移。
- 支持简体中文、繁体中文、英文三种语言的内置文案。
- 支持 `profile` / `registration` 两种场景样式，以及 `placeholder`、`title`、`monthSuffix`、`onValueChange` 等可配置参数。
