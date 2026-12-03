---
title: Day 2 学习总结：数组、字符串、指针，以及第一个命令解析器
date: 2026-12-03
tags: [C 语言, 学习记录, 指针, 字符串]
summary: 从数组越界踩坑到指针交换，最后写出一个 120 行的串口命令解析器，附逐行注释。
---

## 今天的目标

| 内容 | 状态 |
|---|---|
| 进制转换（十进制 255 为例） | ✅ |
| 数组：定义、遍历、越界 | ✅ |
| 字符串：`\0`、`strlen`、`strcmp` | ✅ |
| 指针：`&`、`*`、数组与指针 | ✅ |
| 综合项目：串口命令解析器 | ✅ |

一天从「数组是什么」写到「能解析 `SETIP 192.168.1.5`」，中间踩了几个典型的坑，全部记录下来。

---

## 一、进制转换：以 255 为例

### 1. 四种进制

| 进制 | 基数 | 数字 | 用途 |
|---|---|---|---|
| 十进制 | 10 | 0~9 | 日常 |
| 二进制 | 2 | 0、1 | 芯片电平 |
| 八进制 | 8 | 0~7 | Linux 权限 |
| 十六进制 | 16 | 0~9、A~F | 寄存器、内存 |

### 2. 十进制 → 二进制：除 2 取余

| 步骤 | 算式 | 商 | 余数 |
|---|---|---|---|
| 1 | 255 ÷ 2 | 127 | 1 |
| 2 | 127 ÷ 2 | 63 | 1 |
| 3 | 63 ÷ 2 | 31 | 1 |
| 4 | 31 ÷ 2 | 15 | 1 |
| 5 | 15 ÷ 2 | 7 | 1 |
| 6 | 7 ÷ 2 | 3 | 1 |
| 7 | 3 ÷ 2 | 1 | 1 |
| 8 | 1 ÷ 2 | 0 | 1 |

余数**从下往上**读：

```
255 = 1111 1111
```

### 3. 十进制 → 八进制、十六进制

- 八进制：`255 = 377`（二进制每 3 位一组：`111 111 111`）；
- 十六进制：`255 = 0xFF`（二进制每 4 位一组：`1111 1111`）。

### 4. 反向：按位权展开

```
0x5A = 5 × 16 + 10 = 90
0xFF = 15 × 16 + 15 = 255
```

### 5. 我犯的错

| 题目 | 我写的 | 正确 | 原因 |
|---|---|---|---|
| 200 转十六进制 | 0x8C | **0xC8** | 高低位写反 |
| 0x5A 转十进制 | 510 | **90** | 不理解“每位乘 16 的幂” |
| 0x2F 转十进制 | 36 | **47** | 把 F 当成 4 了 |

**教训**：十六进制不是把两个数字拼起来，是“每位 × 16 的幂再相加”。

---

## 二、数组

### 1. 数组是什么

**一排连续的、同类型的盒子**，用同一个名字加编号访问。

```c
int a[5];   /* 5 个 int，内存里连续排列 */
```

下标从 **0** 开始，所以 5 个元素是 `a[0] ~ a[4]`。

### 2. 定义与初始化

```c
int a[5];                    /* 5 个元素，值未初始化（垃圾值） */
int b[5] = {1, 2, 3, 4, 5};  /* 全部初始化 */
int c[5] = {1, 2};           /* 只给前两个，其余自动为 0 */
int d[]  = {1, 2, 3};        /* 不写长度，编译器数出来是 3 */
```

### 3. 遍历

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = {90, 85, 77, 60, 95};   /* 定义并初始化 */
    int n = sizeof(scores) / sizeof(scores[0]);  /* 求元素个数：5 */

    for (int i = 0; i < n; i++)              /* i 从 0 到 4 */
    {
        printf("第 %d 个：%d\n", i, scores[i]); /* 打印下标和值 */
    }

    return 0;
}
```

### 4. sizeof 求长度

```c
int scores[5];
sizeof(scores)      /* 整个数组字节数：20 */
sizeof(scores[0])   /* 一个元素字节数：4 */
20 / 4 = 5          /* 元素个数 */
```

**注意**：这个方法只在“数组还在数组身份”时有效。数组传给函数会退化成指针，`sizeof` 就变成 8（指针大小）了。

### 5. 最大的坑：越界

```c
int a[5];
a[5] = 100;    /* 错！合法下标只有 0~4 */
```

C 语言**不检查越界**，它会去改数组外面的内存，结果不可预测。

### 练习 1：求最小值

```c
#include <stdio.h>

int main(void)
{
    int a[6] = {12, 45, 7, 23, 56, 9};           /* 待处理的数组 */
    int n = sizeof(a) / sizeof(a[0]);            /* 元素个数：6 */
    int min = a[0];                              /* 先假设第一个最小 */

    for (int i = 1; i < n; i++)                  /* 从第二个开始比较 */
    {
        if (a[i] < min)                          /* 发现更小的 */
        {
            min = a[i];                          /* 更新最小值 */
        }
    }

    printf("最小值：%d\n", min);                  /* 输出 7 */
    return 0;
}
```

输出：

```
最小值：7
```

### 练习 2：逆序输出

```c
#include <stdio.h>

int main(void)
{
    int a[6] = {12, 45, 7, 23, 56, 9};
    int n = sizeof(a) / sizeof(a[0]);            /* 6 */

    for (int i = n - 1; i >= 0; i--)             /* 从最后一个开始，倒着走 */
    {
        printf("%d ", a[i]);                     /* 输出 56 23 45 12 9 7 */
    }
    printf("\n");

    return 0;
}
```

**关键点**：

- 起点是 `n - 1`（最后一个下标）；
- 条件是 `i >= 0`，不能写 `i > 0`；
- 循环变量必须是 `int`，用 `unsigned` 会死循环（减到 0 再减会绕回最大值）。

### 进阶：真正反转数组（原地交换）

“倒着打印”只是输出顺序变了，数组本身没动。想真的反转，用首尾交换：

```c
#include <stdio.h>

int main(void)
{
    int a[6] = {1, 2, 3, 4, 5, 6};
    int n = sizeof(a) / sizeof(a[0]);            /* 6 */
    int i = 0;                                   /* 左边指针 */
    int j = n - 1;                               /* 右边指针 */

    while (i < j)                                /* 还没走到中间 */
    {
        int temp = a[i];                         /* 保存左边的值 */
        a[i] = a[j];                             /* 右边写到左边 */
        a[j] = temp;                             /* 保存的值写到右边 */
        i++;                                     /* 左指针右移 */
        j--;                                     /* 右指针左移 */
    }

    for (int k = 0; k < n; k++)
    {
        printf("%d ", a[k]);                     /* 6 5 4 3 2 1 */
    }
    printf("\n");

    return 0;
}
```

交换三步法（背下来）：

```c
int temp = a[i];
a[i] = a[j];
a[j] = temp;
```

### 练习 3：统计偶数个数

```c
#include <stdio.h>

int main(void)
{
    int a[6] = {12, 45, 7, 23, 56, 9};
    int n = sizeof(a) / sizeof(a[0]);            /* 6 */
    int count = 0;                               /* 计数器，定义在循环外 */

    for (int i = 0; i < n; i++)                  /* 遍历每个元素 */
    {
        if (a[i] % 2 == 0)                       /* 能被 2 整除就是偶数 */
        {
            count++;                             /* 计数加一 */
        }
    }

    printf("偶数个数：%d\n", count);              /* 输出 2（12 和 56） */
    return 0;
}
```

### 我写错的版本

```c
int oushu = a[0];        /* 固定成 12 */

for (int i = 0; i <= n; i++)   /* 越界：i 最大到了 6 */
{
    if (oushu % 2 == 0)  /* 每次都判断 12，跟 i 无关 */
    {
        temp++;
    }
}
```

运行结果是 **3**，不是 2。原因：

- 循环跑了 7 次（`i = 0~6`）；
- `a[6]` 越界，读到的是 Debug 模式填充的 `0xCC`（204，偶数）；
- 所以多算了一个。

**这就是越界最阴险的地方：不报错，悄悄给你错结果。**

把 `i <= n` 改成 `i < n`，输出就对了。

---

## 三、字符串

### 1. 字符串就是“字符数组 + `\0`”

```c
char s[] = "hello";
```

内存里实际是 **6 个字节**：

```
'h' 'e' 'l' 'l' 'o' '\0'
```

`\0` 是 ASCII 码 0，叫**结束符**。`printf("%s")`、`strlen` 都靠它判断结尾。

### 2. 三种写法

```c
char a[] = "hello";                       /* 自动加 \0，长度 6 */
char b[6] = "hello";                      /* 手动给够空间，6 */
char c[6] = {'h','e','l','l','o','\0'};   /* 逐个字符，必须手动加 \0 */
char d[5] = "hello";                      /* 错！没地方放 \0 */
```

**规则：数组长度至少比字符数多 1。**

### 3. sizeof 和 strlen 的区别

```c
#include <stdio.h>
#include <string.h>

int main(void)
{
    char s[20] = "hello";

    printf("sizeof：%d\n", (int)sizeof(s));   /* 20，数组容量 */
    printf("strlen：%d\n", (int)strlen(s));   /* 5，实际字符数 */

    return 0;
}
```

### 4. 手写 my_strlen（理解原理）

```c
#include <stdio.h>

int my_strlen(const char *s)     /* const：只读，不修改传入的字符串 */
{
    int n = 0;                   /* 计数，从 0 开始 */

    while (s[n] != '\0')         /* 当前字符不是结束符 */
    {
        n++;                     /* 计数加一，下标后移 */
    }

    return n;                    /* 返回字符个数（不含 \0） */
}

int main(void)
{
    char s[] = "STM32F407";
    printf("长度：%d\n", my_strlen(s));   /* 9 */
    return 0;
}
```

`s[n]` 等价于 `*(s + n)`，本质上也是指针偏移。

### 5. 统计数字字符

```c
#include <stdio.h>

int count_digits(const char *s)   /* 只统计，不修改 */
{
    int count = 0;                /* 数字字符计数器 */

    for (int i = 0; s[i] != '\0'; i++)   /* 遍历到结尾 */
    {
        if (s[i] >= '0' && s[i] <= '9')  /* '0' 到 '9' 是连续 ASCII */
        {
            count++;                      /* 是数字就加一 */
        }
    }

    return count;
}

int main(void)
{
    char s[] = "abc123def45";
    printf("数字字符个数：%d\n", count_digits(s));   /* 5 */
    return 0;
}
```

### 6. 反转输出与原地反转

```c
#include <stdio.h>

int my_strlen(const char *s)
{
    int n = 0;
    while (s[n] != '\0') n++;
    return n;
}

/* 只打印反转，不修改字符串 */
void print_reverse(const char *s)     /* const：不需要修改 */
{
    int n = my_strlen(s);             /* 先求长度 */

    for (int i = n - 1; i >= 0; i--)  /* 从最后一个字符开始 */
    {
        printf("%c", s[i]);           /* %c 打印单个字符 */
    }
    printf("\n");
}

/* 真正反转，会修改字符串 */
void reverse_in_place(char *s)        /* 没有 const：要修改内容 */
{
    int n = my_strlen(s);
    int i = 0;                        /* 左指针 */
    int j = n - 1;                    /* 右指针 */

    while (i < j)                     /* 走到中间就停 */
    {
        char temp = s[i];             /* 保存左边字符 */
        s[i] = s[j];                  /* 右边写到左边 */
        s[j] = temp;                  /* 保存的值写到右边 */
        i++;
        j--;
    }
}

int main(void)
{
    char s1[] = "hello";
    print_reverse(s1);                /* olleh */

    char s2[] = "hello";
    reverse_in_place(s2);
    printf("%s\n", s2);               /* olleh，字符串本身变了 */

    return 0;
}
```

### 7. 字符串常见坑

| 坑 | 后果 |
|---|---|
| 数组不够长，放不下 `\0` | 打印越界、乱码 |
| 忘记 `\0` | `printf` 一直往后读 |
| 用 `==` 比较字符串 | 比的是地址，永远不相等 |
| `strcpy` 目标太小 | 缓冲区溢出 |
| 用 `gets` 读输入 | 没有长度限制，危险 |

正确比较：

```c
if (strcmp(a, b) == 0)   /* 相等 */
```

---

## 四、指针

### 1. 指针是什么

**指针 = 存地址的变量。**

```c
int a = 42;       /* a 里存 42 */
int *p = &a;      /* p 里存 a 的地址 */
```

| 符号 | 名字 | 作用 |
|---|---|---|
| `&` | 取地址 | `&a` 得到 a 的地址 |
| `*` | 解引用 | `*p` 访问 p 指向的变量 |

### 2. 通过指针读写

```c
#include <stdio.h>

int main(void)
{
    int a = 42;          /* 普通变量 */
    int *p = &a;         /* p 指向 a */

    printf("%d\n", *p);  /* 42，通过指针读 */
    *p = 100;            /* 通过指针写 */
    printf("%d\n", a);   /* 100，a 也变了 */

    return 0;
}
```

### 3. 指针和数组

```c
int a[3] = {10, 20, 30};
int *p = a;          /* 数组名就是首元素地址，等价 &a[0] */

*p        /* 10 */
*(p + 1)  /* 20 */
p[2]      /* 30，指针也能用下标 */
```

**`p[i]` 和 `*(p + i)` 完全等价。**

`p++` 不是加 1 字节，而是**加一个元素的大小**（int 就是 4 字节）。

### 4. 指针的用途：修改函数外的变量

C 语言参数是值传递，直接传变量改不了外面：

```c
void swap_wrong(int x, int y)   /* 只交换了副本 */
{
    int t = x;
    x = y;
    y = t;
}
```

传指针才行：

```c
#include <stdio.h>

void swap(int *px, int *py)   /* 接收两个地址 */
{
    int t = *px;              /* 保存 px 指向的值 */
    *px = *py;                /* py 的值写到 px 指向的位置 */
    *py = t;                  /* 保存的值写到 py 指向的位置 */
}

int main(void)
{
    int a = 10, b = 20;
    swap(&a, &b);             /* 传地址 */
    printf("a=%d b=%d\n", a, b);   /* a=20 b=10 */
    return 0;
}
```

内存变化：

| 步骤 | a | b | t |
|---|---|---|---|
| 初始 | 10 | 20 | — |
| `t = *px` | 10 | 20 | 10 |
| `*px = *py` | 20 | 20 | 10 |
| `*py = t` | 20 | 10 | 10 |

**记住：想让函数修改实参，就传指针。**

### 5. 指针遍历数组求和

```c
#include <stdio.h>

int main(void)
{
    int a[5] = {1, 2, 3, 4, 5};
    int n = sizeof(a) / sizeof(a[0]);   /* 5 */
    int *p = a;                         /* 指向第一个元素 */
    int sum = 0;                        /* 累加器 */

    for (int i = 0; i < n; i++)         /* 走 n 次 */
    {
        sum += *p;                      /* 加上当前值 */
        p++;                            /* 指针后移一个元素 */
    }

    printf("总和：%d\n", sum);           /* 15 */
    return 0;
}
```

### 6. 指针版 strlen

```c
#include <stdio.h>

int my_strlen_ptr(const char *s)
{
    const char *p = s;      /* p 指向字符串开头 */

    while (*p != '\0')      /* 当前字符不是结束符 */
    {
        p++;                /* 指针后移 */
    }

    return (int)(p - s);    /* 两个指针相减 = 相隔的元素个数 */
}

int main(void)
{
    printf("%d\n", my_strlen_ptr("STM32"));   /* 5 */
    return 0;
}
```

### 7. 指针常见错误

| 错误 | 说明 |
|---|---|
| `int *p; *p = 5;` | 野指针，没指向有效内存 |
| 不判断 NULL 就解引用 | 崩溃 |
| `int *p = &c;`（c 是 char） | 类型不匹配 |
| 指针越界 | 指向数组外 |

安全写法：

```c
int *p = NULL;
p = &a;
if (p != NULL)
{
    printf("%d\n", *p);
}
```

---

## 五、综合项目：串口命令解析器

### 1. 需求

处理一组命令：

```c
"LED ON"
"LED OFF"
"SETIP 192.168.1.5"
"GET TEMP"
"HELP"
"FOO BAR"
```

输出对应响应，未知命令也要容错。

### 2. 思路

一条命令 = **命令字 + 空格 + 参数**：

```
"SETIP 192.168.1.5"
  ↑      ↑
命令字   参数
```

步骤：

1. 找第一个空格，分出命令字和参数；
2. 比较命令字（`strcmp`）；
3. 有参数就取出来用；
4. 没有匹配就报未知命令。

### 3. 完整代码（逐行注释）

```c
#include <stdio.h>
#include <string.h>

/* 函数声明 */
int cmd_len(const char *s);                                  /* 求命令字长度 */
int get_cmd(const char *s, char *out, int out_size);         /* 取出命令字 */
const char *get_arg(const char *s);                          /* 取参数指针 */
void exec_cmd(const char *cmd, const char *arg);             /* 执行命令 */

/* 求命令字长度：数到空格或结尾 */
int cmd_len(const char *s)
{
    int i = 0;                          /* 下标从 0 开始 */

    while (s[i] != '\0' && s[i] != ' ') /* 没到结尾也没到空格 */
    {
        i++;                            /* 继续往后数 */
    }

    return i;                           /* 返回字符个数 */
}

/* 把命令字复制到 out，返回长度 */
int get_cmd(const char *s, char *out, int out_size)
{
    int i = 0;                          /* 下标 */

    while (s[i] != '\0' && s[i] != ' ' && i < out_size - 1)  /* 三个停止条件 */
    {
        out[i] = s[i];                  /* 复制一个字符 */
        i++;                            /* 下标后移 */
    }

    out[i] = '\0';                      /* 补上结束符 */

    return i;                           /* 返回复制的长度 */
}

/* 返回参数起点，没有参数返回 NULL */
const char *get_arg(const char *s)
{
    const char *p = s;                  /* p 从开头走 */

    while (*p != '\0' && *p != ' ')     /* 跳过命令字 */
    {
        p++;
    }

    if (*p == ' ')                      /* 停在空格上 */
    {
        p++;                            /* 跳过这个空格 */
    }

    if (*p == '\0')                     /* 已经到结尾 */
    {
        return NULL;                    /* 没有参数 */
    }

    return p;                           /* 指向参数开头 */
}

/* 根据命令字和参数执行对应动作 */
void exec_cmd(const char *cmd, const char *arg)
{
    if (strcmp(cmd, "LED") == 0 && arg != NULL)   /* LED 命令，且有参数 */
    {
        if (strcmp(arg, "ON") == 0)               /* 参数是 ON */
        {
            printf("[响应] LED 已打开，当前状态：ON\n");
        }
        else if (strcmp(arg, "OFF") == 0)         /* 参数是 OFF */
        {
            printf("[响应] LED 已关闭，当前状态：OFF\n");
        }
        else                                      /* 其他参数 */
        {
            printf("[响应] 参数错误：%s\n", arg);
        }
    }
    else if (strcmp(cmd, "SETIP") == 0 && arg != NULL)  /* SETIP 命令 */
    {
        printf("[响应] 服务器地址已设置为 %s\n", arg);
    }
    else if (strcmp(cmd, "GET") == 0 && arg != NULL)    /* GET 命令 */
    {
        if (strcmp(arg, "TEMP") == 0)             /* 查询温度 */
        {
            printf("[响应] 当前温度：25.3 C\n");
        }
        else
        {
            printf("[响应] 不支持的查询：%s\n", arg);
        }
    }
    else if (strcmp(cmd, "HELP") == 0)            /* HELP 命令 */
    {
        printf("[支持的命令]\n");
        printf("  LED ON / LED OFF\n");
        printf("  SETIP <ip>\n");
        printf("  GET TEMP\n");
    }
    else                                          /* 其他命令 */
    {
        printf("[响应] 未知命令：%s\n", cmd);
    }
}

/* 主流程：依次处理每条命令 */
int main(void)
{
    const char *cmds[] = {              /* 命令表，指针数组 */
        "LED ON",
        "LED OFF",
        "SETIP 192.168.1.5",
        "GET TEMP",
        "HELP",
        "FOO BAR",
    };

    int n = sizeof(cmds) / sizeof(cmds[0]);   /* 命令条数：6 */

    printf("共%d条\n", n);

    for (int i = 0; i < n; i++)               /* 遍历每条命令 */
    {
        char name[32] = {0};                  /* 存放命令字，初始化为 0 */
        int len = get_cmd(cmds[i], name, sizeof(name));  /* 取出命令字 */
        const char *arg = get_arg(cmds[i]);   /* 取参数 */

        (void)len;                            /* 暂时不用，避免警告 */

        printf("[命令] %s\n", cmds[i]);       /* 打印原命令 */
        exec_cmd(name, arg);                  /* 执行 */
        printf("\n");                         /* 空行分隔 */
    }

    return 0;
}
```

### 4. 运行结果

```
共6条
[命令] LED ON
[响应] LED 已打开，当前状态：ON

[命令] LED OFF
[响应] LED 已关闭，当前状态：OFF

[命令] SETIP 192.168.1.5
[响应] 服务器地址已设置为 192.168.1.5

[命令] GET TEMP
[响应] 当前温度：25.3 C

[命令] HELP
[支持的命令]
  LED ON / LED OFF
  SETIP <ip>
  GET TEMP

[命令] FOO BAR
[响应] 未知命令：FOO
```

### 5. 这道题学到什么

| 能力 | 对应代码 |
|---|---|
| 字符串遍历 | `cmd_len`、`get_arg` 里的 `while` |
| 字符串比较 | `strcmp(cmd, "LED") == 0` |
| 指针返回子串 | `get_arg` 返回参数起点 |
| 缓冲区安全 | `i < out_size - 1` 防止写溢出 |
| 容错设计 | `arg != NULL`、未知命令分支 |

### 6. 可以继续改进的点

1. **多个空格**：把 `if (*p == ' ')` 改成 `while (*p == ' ')`；
2. **大小写**：`strcmp` 区分大小写，可先转成大写再比；
3. **空命令**：`""` 时命令字为空，会走到“未知命令：”；
4. **超长命令**：`get_cmd` 会截断，但返回值仍是截断后的长度。

---

## 六、今天踩的坑汇总

| 坑 | 原因 | 解决 |
|---|---|---|
| 循环 `i <= n` | 多跑一轮，越界读 `a[n]` | 改为 `i < n` |
| 偶数个数算出 3 | 越界读到 0xCC（204，偶数） | 同上 |
| `sum` 在循环里重新定义 | 变量遮蔽，外层永远是 0 | 在循环外定义 |
| 倒序循环用 `unsigned` | 减到 0 再减会绕回最大值 | 用 `int` |
| 用 `==` 比较字符串 | 比的是地址 | 用 `strcmp` |
| 数组长度用 `sizeof` 传给函数 | 数组退化成指针 | 额外传长度参数 |
| `min < a[i] ? min : a[i+1];` | 三元结果没赋值 | 写成 `min = ...` 或 `if` |
| `i` 没定义就用 | 未声明标识符 | 先 `int i = 0;` |

---

## 七、自测题

1. `int a[5];` 的合法下标范围是多少？
2. `char s[] = "hello";` 占几个字节？`strlen(s)` 是多少？
3. 为什么数组传给函数后不能用 `sizeof` 求长度？
4. `int *p = &a;` 中 `*p` 和 `&a` 分别是什么？
5. `p[i]` 和 `*(p + i)` 是否等价？

答案：

1. `0 ~ 4`；
2. 6 字节、5；
3. 数组参数会退化成指针，`sizeof` 得到指针大小（8）；
4. `*p` 是 a 的值，`&a` 是 a 的地址；
5. 等价。

---

## 八、明天计划

**结构体、枚举、位运算**：

- `struct` 把一组数据打包；
- `enum` 让状态可读；
- `& | ^ ~ << >>` 操作寄存器位。

这些是 HAL 库和寄存器编程的基础，也是嵌入式面试的高频考点。

---

## 九、今日感受

从“数组是什么”到写出一个带容错的命令解析器，一天跨度很大。

最大的收获不是某个语法，而是**学会用调试的方式找问题**：

- 越界导致结果错，打印每一轮就能看出来；
- 指针传参不理解，画内存表就清楚了；
- 函数写混了，拆成单一职责就好了。

C 语言不复杂，但**细节很多**，每一条都值得亲手踩一次。
