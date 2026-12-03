# 项目镜像同步与应用商店发布

来源：[发布流程](https://developer.lazycat.cloud/publish-app.html)、[上架审核指南](https://developer.lazycat.cloud/store-submission-guide.html)。提交前执行 `references/spec-sync.md` 并读取当前原文；以下是检查清单，不是“保证审核通过”。

## 1. 同步项目镜像

1. 首次使用官方镜像仓库时，注册[社区账号](https://lazycat.cloud/login?redirect=https://developer.lazycat.cloud/)，到[开发者中心](https://developer.lazycat.cloud/manage)申请开发者资格。
2. 为懒猫微服私有云同步项目镜像时，逐个确认源镜像及其标签提供 `linux/amd64`（`x86_64`），只同步这一架构。若源镜像缺少 `linux/amd64`，报告具体镜像和标签，并暂停同步该镜像。
3. 向 `registry.lazycat.cloud` 同步时，对每个要复制的镜像显式传 `--arch amd64`。执行前用 `lzc-cli appstore copy-image --help` 核对当前 CLI 的参数。同步成功后，在源 manifest 中将对应引用替换为实际返回的镜像地址。

```bash
# 官方演示镜像；实际提交使用已核实版本的目标镜像
lzc-cli appstore copy-image --arch amd64 alpine:3.18
```

命令输出形如 `registry.lazycat.cloud/<社区用户名>/<镜像>:<内容tag>`。不要在可执行 shell 示例中把尖括号占位符当作真实参数，也不要把示例 tag 当作当前最新。

2026-12-03 核对[官方发布流程原文](https://gitee.com/lazycatcloud/lzc-developer-doc/raw/master/docs/publish-app.md)（SHA-256 `ff4d5e6e2244dcb194184149ea1aea30431942dc23b2a2aafe030373054445d6`）及[官方 lzc-cli 2.0.9](https://www.npmjs.com/package/@lazycatcloud/lzc-cli/v/2.0.9) 的 `copy-image` 参数。

官方仓库的 tag 按镜像 ID 固化。`copy-image` 由服务端拉取，源镜像须公网可访问。未被商店应用引用的镜像可能被回收，微服外部访问有限速。

## 2. 八项审核检查

普通外部镜像上架前依官方要求复制到官方镜像仓库，并核实版本、架构、许可证、持久化和首次登录。内嵌镜像方案按当前商店政策核验。

1. **资料完备**：logo、名称、描述、截图齐全；名称、描述、usage 支持多语言，语言标签按 BCP 47。V2 locales 放 package.yml。
2. **可安装与加载**：测试首装、依赖可达、首次加载及加载响应。
3. **质量稳定**：无严重崩溃、闪退。
4. **速度**：启动、响应不超过五分钟；不要无限健康等待。
5. **场景适配**：硬件功能真机测试并提供型号；特殊场景实测；不支持应用内更新时去掉干扰性更新提示。
6. **场景有效**：有真实用户用途；开发库/中间件原则上不允许单独上架；工具应关联相关文件类型。
7. **数据持久化**：重启、升级后数据不丢；实例模式改变须数据迁移/恢复方案。
8. **免密登录**：支持 OIDC 或 inject 自动填充/学习等官方机制；用户首次/后续登录应满足官方弱感知体验要求。必须实际验证，不能只加一段 inject 就声称支持。

免密依据：[OIDC](https://developer.lazycat.cloud/advanced-oidc.html)、[免密专题](https://developer.lazycat.cloud/advanced-inject-passwordless-login.html)。若上游需要业务账号，必须说明账号创建/凭据来源、隔离与改密路径，避免所有用户共享高权限账号。

## 3. 构建、验证与提交

**LPK V2 构建要求 lzc-cli >=2.0.0、lzcos >=1.5.0**。官方发布页中的 CLI 1.2.54 是历史 appstore 提交能力门槛，不能替代 V2 构建门槛。

```bash
lzc-cli --version
lzc-cli project release -o release.lpk
# 完成安装、升级、权限、免密登录、真实设备测试后，经用户授权再提交：
lzc-cli appstore publish ./release.lpk
```

不要因用户只让“构建/审核”就直接发布或安装；这些动作会影响远端状态。发布前交付校准来源、包名/版本、使用能力版本门槛、测试结论、未验证项与待授权动作。

高权限 override、硬件/特定模型兼容等必须说明风险并按官方要求沟通。违法、破解等不合规应用不能上架；不得宣称特殊权限功能一定通过审核。
