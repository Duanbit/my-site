---
title: 从数组到结构体：C 语言数据组织的一次进阶
date: 2026-12-05
tags: [C 语言, 学习记录, 结构体, typedef, 指针]
summary: 从结构体数组、typedef 到结构体指针和 ->，记录一次从数组思维走向结构体思维的 C 语言学习复盘。
draft: false
---

今天的学习从一个小测验开始。

测验内容还是熟悉的循环、数组、函数和指针，但真正让我卡住的，不是语法本身，而是几个很小的细节：数组下标范围、函数返回值、`p` 和 `*p` 的区别，以及两数之和里 `j` 应该从哪里开始。

复习之后，今天进入了新的内容：结构体。

## 一、为什么需要结构体

之前保存多个成绩，可以用数组：

```c
int scores[] = {90, 75, 88};
```

但如果一个学生既有学号又有成绩，继续用多个数组就会变得很乱：

```c
int ids[] = {1, 2, 3};
int scores[] = {90, 75, 88};
```

结构体可以把属于同一个对象的数据打包在一起：

```c
struct Student
{
    int id;
    int score;
};
```

一个 `Student` 现在同时包含学号和成绩。

这让我第一次感觉到：数组是在组织多个同类数据，结构体是在组织一个对象的多个属性。

## 二、结构体数组

结构体数组就是每个元素都是一个结构体：

```c
struct Student students[3] =
{
    {1, 90},
    {2, 75},
    {3, 88}
};
```

遍历时使用：

```c
students[i].id
students[i].score
```

这里我一开始犯了一个小错：结构体定义放在函数声明后面，导致编译器还不认识 `struct Student`。后来明白了，结构体必须先定义，再被函数使用。

## 三、typedef：给类型起别名

每次都写 `struct Student` 有点长，于是今天学了 `typedef`：

```c
typedef struct
{
    int id;
    int score;
} Student;
```

以后就可以直接写：

```c
Student s;
Student students[5];
Student *p;
```

`typedef` 不会创建变量，也不会分配内存，它只是给类型起一个别名。

我也第一次分清：

```text
typedef struct { ... } Student;   Student 是类型
Student s;                        s 才是变量
```

## 四、结构体指针和 ->

结构体变量用 `.` 访问成员：

```c
Student s = {1, 90};
printf("%d\n", s.id);
```

结构体指针用 `->`：

```c
Student *p = &s;
printf("%d\n", p->id);
```

`p->id` 等价于：

```c
(*p).id
```

今天还写了一个只读打印函数：

```c
void print_student(const Student *s)
{
    printf("学号 %d，成绩 %d\n", s->id, s->score);
}
```

`const` 表示函数只能读取学生信息，不能通过指针修改。

调用时传入结构体地址：

```c
print_student(&students[i]);
```

这和自己最开始写的时候很不一样。以前总想着在函数里再创建一个指针，后来才明白：参数 `s` 本身已经是结构体指针了，直接 `s->id` 就可以。

## 五、用函数处理结构体数组

今天还写了几个函数：

- 查找最高分学生的下标；
- 按学号查找学生；
- 给所有学生加分；
- 修改单个学生的成绩。

其中查找最高分时，我一开始犯了一个错：函数名是 `find_top_index`，但我返回了最高分 `max`，而不是最高分所在的下标。

后来改成：

```c
int max_index = 0;

for (int i = 1; i < n; i++)
{
    if (s[i].score > s[max_index].score)
    {
        max_index = i;
    }
}

return max_index;
```

这让我意识到：函数名叫什么，返回值就应该和它对应。

## 六、今天踩的坑

今天有几个错误很有代表性：

1. 定义的是 `struct student`，使用时写成了 `struct Student`，C 语言区分大小写；
2. 结构体定义放在函数声明之后，编译器不认识类型；
3. 按学号查找后，把学号 `id` 当成了数组下标；
4. 在 `main` 里定义了名为 `update_score` 的变量，覆盖了同名函数；
5. 把 `void` 函数直接放进 `printf` 参数里；
6. 结构体指针判断写成了 `*p == NULL`，正确应该是 `p == NULL`。

这些错误看起来都是小问题，但每一个都能让程序编译失败或者输出错误。

## 七、最终的打印函数

今天最后完成的结构体程序：

```c
#include <stdio.h>

typedef struct
{
    int id;
    int score;
} Student;

void print_student(const Student *s)
{
    printf("学号 %d，成绩 %d\n", s->id, s->score);
}

int main(void)
{
    Student students[] =
    {
        {1, 90},
        {2, 75},
        {3, 88},
        {4, 100},
        {5, 60}
    };

    int n = sizeof(students) / sizeof(students[0]);

    for (int i = 0; i < n; i++)
    {
        print_student(&students[i]);
    }

    return 0;
}
```

输出：

```text
学号 1，成绩 90
学号 2，成绩 75
学号 3，成绩 88
学号 4，成绩 100
学号 5，成绩 60
```

## 八、今天的收获

今天最大的进步，是开始从数组思维转向结构体思维：

```text
数组：保存多个同类型数据
结构体：把一个对象的多个属性打包
结构体数组：保存多个对象
typedef：给类型起一个更好写的名字
结构体指针：通过地址访问和修改结构体
```

目前我还不能说已经完全熟练，但至少已经能独立写出结构体数组的遍历、查找和修改，也能看懂 `->` 和 `typedef` 的写法。

## 九、下一步

接下来准备继续练习：

1. 用结构体数组求平均分；
2. 按成绩从高到低排序学生；
3. 写一个结构体版学生成绩管理小项目；
4. 继续巩固指针、函数返回值和输入校验。

学习 C 语言的过程，就是不断把看起来懂了的语法，变成自己能独立写出来的代码。

今天又往前推进了一点。