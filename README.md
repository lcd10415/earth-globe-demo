# 3D Earth Globe Demo

客户演示用 3D 地球 Demo，基于开源包 [`flutter_earth_globe`](https://github.com/Pana-g/flutter_earth_globe)。

## 演示要点

- 跨端：同一套 Flutter 代码可打 **iOS / Android / macOS / Windows / Web**
- 主体为可交互 3D 地球，城市点位使用真实经纬度（如北京 39.90°N, 116.41°E）
- 支持旋转、缩放、聚焦城市、航线连线

## 在线演示

部署后访问：https://lcd10415.github.io/earth-globe-demo/

> Web 版需 WASM；客户最终交付可为原生 App（非网页）。

## 本地运行

```bash
flutter pub get
flutter run -d macos          # 桌面
flutter run -d chrome --wasm  # 浏览器（演示用）
```

## Web 构建

```bash
flutter build web --wasm --base-href /earth-globe-demo/
```
