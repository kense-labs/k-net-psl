# k-net-psl

K0416 · 公共后缀表 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Public Suffix List (PSL) 规则匹配：支持普通后缀、通配符 *.rule 与例外 !rule，并计算可注册域 eTLD+1。

## 架构与安装

根门面 [`net_psl.k`](net_psl.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import net_psl;`：

```sh
k add kense-labs/k-net-psl --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](net_psl.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：普通规则、通配符规则、例外规则覆盖、裸后缀与非法域名组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
