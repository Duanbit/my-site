export const profile = {
  name: '段萱',
  title: '嵌入式软件工程师',
  focus: 'STM32 / 物联网方向',
  tagline: '能把一块板子从点亮、驱动到联网、上位机，完整走一遍。',
  location: '西安 / 深圳',
  status: '随时到岗',
  email: 'duanxuanbit@outlook.com',
  github: 'https://github.com/Duanbit',
  gitee: 'https://gitee.com/cokali',
  skills: [
    {
      group: '编程语言',
      items: ['C（熟练）', 'C++（了解）', 'Python（上位机 / 脚本）'],
    },
    {
      group: 'MCU / RTOS',
      items: ['STM32F1 / F4', '裸机与 FreeRTOS', 'NVIC / SysTick / DMA / FSMC / DWT'],
    },
    {
      group: '外设 / 总线',
      items: ['UART', 'I2C', 'SPI', 'ADC', 'PWM', 'FSMC', '软件模拟 I2C', '单总线', '红外 NEC'],
    },
    {
      group: '通信 / 协议',
      items: ['TCP/IP', 'MQTT', 'HTTP', 'JSON', 'ESP8266 AT 指令'],
    },
    {
      group: '调试 / 工具',
      items: ['Keil MDK', 'STM32CubeMX', 'J-Link', '示波器', '逻辑分析仪', 'Linux GCC / GDB', 'Git'],
    },
  ],
  education: {
    school: '西安航空学院',
    major: '物联网工程（本科）',
    period: '2021.09 – 2025.07',
    courses: 'C 语言、数据结构、嵌入式系统、模拟/数字电子技术、计算机组成原理、单片机原理与接口技术',
  },
  internship: {
    company: '西安翔腾微电子科技有限公司',
    role: '测试工程师',
    period: '2024.12 – 2025.04',
    points: [
      '负责某款芯片 GPIO、UART、SPI、I2C 等驱动调试，执行测试用例并完成功能验证与性能评估；',
      '参与 PCB 硬件测试与故障排查，配合示波器、万用表定位信号与焊接问题；',
      '完成高低温、负载等极端环境测试，记录并跟踪问题闭环；',
      '撰写调试报告、接口说明与用户手册等技术文档。',
    ],
  },
  awards: [
    '2024 年中国大学生计算机设计大赛 西北赛区 省级二等奖',
    '高速 PCB 设计工程师（初级）职业技术证书',
  ],
  summary: [
    '能独立完成“原理图 / PCB → 固件 → 上位机”的完整链路，有从 0 到 1 交付并稳定运行的项目经验；',
    '习惯用示波器、逻辑分析仪定位问题，具备完整的调试记录与接口文档撰写经验；抗压能力强，可接受长期出差。',
  ],
};
