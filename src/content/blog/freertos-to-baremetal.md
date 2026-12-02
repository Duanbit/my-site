---
title: 为什么我把 FreeRTOS 换成了裸机主循环
date: 2026-11-30
tags: [FreeRTOS, STM32, 架构]
summary: 不是 FreeRTOS 不好，而是这个项目的规模和我的调试能力，撑不起它的问题排查成本。
---

项目最初用 FreeRTOS 分了四个任务：采样、通信、UI、监控。编译通过，但一上板就 HardFault，最后决定改成裸机主循环。

## 遇到的问题

任务刚启动就进 HardFault，CFSR 显示 `INVPC`，栈里的 PC 指向了字符串常量区。

排查过程：

1. 先怀疑任务栈太小，把栈从 512 加到 1024 words，没用；
2. 怀疑 newlib 的 `printf` 不可重入，改成直接串口输出，没用；
3. 看 `basepri` 寄存器，发现它一直是 `0x50`——**调度器启动前创建队列时进入了临界区，退出后 BASEPRI 没有恢复**，导致 SysTick（优先级 0xF0）被屏蔽，`HAL_GetTick()` 永远不变。

## 尝试修复

```c
__set_BASEPRI(0);          // 启动调度器前手动清零
vTaskStartScheduler();
```

SysTick 恢复了，但 HardFault 依然偶发。对这个项目来说，继续深挖的收益已经低于成本。

## 决策

项目规模：4 个模块、单核、无复杂同步需求。用裸机主循环 + `HAL_GetTick()` 时间片完全够用：

```c
for (;;) {
    now = HAL_GetTick();
    if (now - last_sample >= period) { sample(); last_sample = now; }
    if (now - last_ui >= 100)        { refresh_ui(); last_ui = now; }
    app_wifi_poll(&t);
    app_uart_poll();
}
```

改完当天就稳定运行，功能一个没少，RAM 还省了 32 KB 的 RTOS 堆。

## 我的看法

- **FreeRTOS 适合**：任务多、有阻塞等待、需要优先级抢占；
- **裸机适合**：任务少、都是短平快、时序要求明确。

不要为了“简历上写 RTOS”而硬上。先让项目跑稳，再谈架构。
