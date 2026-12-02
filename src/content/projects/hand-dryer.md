---
title: 自动消毒干手机
summary: 红外感应 + 喷雾消毒 + PWM 热风烘干，ESP8266 + MQTT 接入 OneNET 云平台。
period: 2024.09 – 2025.03
stack: [STM32F103, C, ESP8266, MQTT, OneNET, STM32CubeMX]
order: 2
---

## 项目背景

课程实训项目：做一个“手伸过去就自动消毒 + 烘干”的设备，并把运行状态上报到云平台，手机端可以查看。

## 系统组成

- 主控：STM32F103C8T6；
- 检测：红外对管，检测手部靠近；
- 执行：喷雾模块（消毒）+ PWM 驱动加热风扇（烘干）；
- 通信：ESP8266，UART AT 指令；
- 云平台：OneNET，MQTT 协议。

## 我的工作

1. 用 STM32CubeMX 配置 GPIO、PWM、UART、定时器；
2. 在 Keil5 中用 C 写状态机，协调“待机 → 检测到手 → 喷雾 → 热风 → 冷却”的时序；
3. UART 驱动 ESP8266，移植 MQTT 协议接入 OneNET，建立设备与移动端的双向数据通道；
4. 完成从手部感应、自动喷雾烘干到状态上云的完整闭环，并编写使用说明。

## 状态机设计

```c
switch (state) {
case IDLE:      if (hand_detected()) state = SPRAY; break;
case SPRAY:     spray_on();  if (timeout(800))  state = DRY;   break;
case DRY:       fan_pwm(70); if (timeout(6000)) state = COOL;  break;
case COOL:      fan_off();   if (timeout(1000)) state = IDLE;  break;
}
```

每个状态都有超时保护，避免传感器误触发导致设备一直喷雾。

## 结果

- 手部检测到出风约 1 秒内完成；
- 云端能实时看到设备状态与累计使用次数；
- 整个流程无需手动操作。

## 收获

第一次完整接触“设备 + 云平台 + 手机端”的物联网链路，理解了 MQTT 的发布/订阅模型，也踩过 AT 指令超时、MQTT 心跳丢失这些坑。
