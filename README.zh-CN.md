# WWMI Bone Grab

[English](README.md) · **简体中文** · [日本語](README.ja.md)

[下载安装器](https://github.com/levox00/WWMI-BoneGrab/releases/latest/download/WWMI_Setup.py) · [版本与校验值](https://github.com/levox00/WWMI-BoneGrab/releases/latest) · [反馈问题](https://github.com/levox00/WWMI-BoneGrab/issues)

在兼容的《鸣潮》角色外观模组上，按住 **Alt + F**，用鼠标左键拖动一缕头发、指尖或衣袖。Bone Grab 会根据蒙皮权重选择骨骼。你还可以通过两个开关控制相连的骨骼如何跟随。

<p align="center"><img src="docs/f7.png" width="520" alt="F7 面板中的 ChestMotion 滑块与两个实验性骨骼开关"></p>

*图中两个开关均已开启。每次重新加载后，它们默认关闭。*

## 0.14.0 的相机控制与四肢活动范围

把视角转到角色侧面，按住 **Alt + F**，用鼠标左键左右拖动脚部。默认情况下，拖动方向跟随相机。在 **F7** 面板中启用 **Bend parent chain** 后，膝盖或手肘会随之弯曲，髋部或肩部保持固定。手脚能移动多远取决于估算的骨段长度。头发和单个关节仍有安全距离限制。

无法读取相机数据时，拖动会暂停。按住 **Alt + F** 并按 **R** 可手动切换方向。按 **F10** 可恢复相机模式，同时重置两个开关。

**从 0.13.0 升级**时，请运行新版安装器，扫描原始角色模组目录，核对变更后选择 **Apply patch**。原有的 0.13 版角色补丁和骨骼链数据仍然兼容。请勿用手动安装包中的空白文件覆盖本机的 `Chains13.buf` 和 `BoneMap.buf`。

## 快速安装

需要 Windows、已配置 WWMI 的 XXMI Launcher、兼容的角色模组，以及带 Tkinter 的 Python 3.10 或更高版本。安装器只使用 Python 标准库，界面为英文。

1. 下载 **[WWMI_Setup.py](https://github.com/levox00/WWMI-BoneGrab/releases/latest/download/WWMI_Setup.py)** 并用 Python 打开。安装器已内置全部运行文件，只需下载这一个文件。
2. 确认 **WWMI Mods** 指向 WWMI 下的 `Mods` 文件夹。将 **Skin folder** 设为角色模组的原始目录，或选择上级目录批量扫描。使用 IMM 时请选择存放模组原件的目录，扫描会跳过链接目录。
3. 只需要拖动功能时选择 **Bone Grab**。要同时添加适用的 Chest Motion 配置，请选择 **Patch all**。点击 **Scan**，检查列表后再点击 **Apply patch**。若只想修改一个模组，请只选择该模组的目录。
4. 如有需要，在模组管理器中启用角色模组与 ChestMotion。进入游戏后单独按 **F10** 重新加载 WWMI。
5. 按 **F7**，打开两个实验性开关并关闭面板。按住 **Alt + F**，用鼠标左键拖动。先松开鼠标，观察骨骼回到原位。

### 试着拖动一缕头发

选择一缕清晰可见的头发，从中间向侧面轻轻拖动。**Move child bones** 让发梢跟随，**Bend parent chain** 让朝向发根的部分逐节弯曲。关闭两个开关时只移动选中的骨骼。两者同时开启时，识别出的面部控制骨骼可随头部整体移动。

| 操作 | 功能 |
| --- | --- |
| 按住 **Alt + F** 并用左键拖动 | 选取并拖动骨骼 |
| 按住 **Alt + F** 时按 **R** | 依次切换 +X、+Y、−X、−Y，然后回到相机模式 |
| 按住 **Alt + V** 并用左键拖动 | 使用表面拖动模式 |
| **F7** | 打开或关闭控制面板与实时曲线 |
| **Ctrl + F7** | 固定或取消固定曲线 |
| **F10** | 重新加载 WWMI 并重置实验性开关 |

滑块控制 ChestMotion 的倍率，范围为 **0× 至 3×**。**1×** 保持原始动态。滑块不会改变拖动距离。

## 扫描结果与限制

- **+ head** 表示检测到了可能的头部锚点。工具会结合共享权重、三角形边和网格分区追踪长发，即使发梢低于肩膀也能继续识别。手臂和腿部的弯曲范围尽量限制在肩部和髋部以内。
- **Single only** 表示无法可靠推断骨骼链。出现 **Missing / invalid mesh** 时，请检查 INI 引用的缓冲文件是否齐全。更换已打补丁模组的网格后，运行 **Rebuild chains**。
- 即使没有匹配的 Chest Motion 配置，也可能正常拖动。实时曲线只显示 ChestMotion 的变化。
- 本工具改变渲染时的姿势，无法驱动游戏内部的物理或碰撞系统。不同的骨骼索引表、遮挡和重叠发束可能导致误选或只有部分骨骼跟随。可以尝试换个角度，或关闭两个开关。

## 备份与还原

首次扫描会把 INI 备份到 `%LOCALAPPDATA%\PullGrab\Backups`。以后的扫描会补充新文件。首次发现的文件可能已被修改，工具会根据可验证的备份记录判断原始版本。

- **Revert → Restore vanilla INIs** 还原所选目录内能确认原始版本的角色 INI。缺失文件和无法识别的改动会被跳过。
- **Revert → Restore selected** 按原路径撤销某次有日期记录的修改。请先核对目标目录。工具会在替换前备份当前文件。
- 请另行保留完整模组。备份包含 INI 与受管理的骨骼链数据变更，不包含网格或纹理。还原角色模组后，共用运行文件会保留。

## 手动安装与源码

可选的 **[运行文件 ZIP](https://github.com/levox00/WWMI-BoneGrab/releases/download/v0.14.0/WWMI-BoneGrab-v0.14.0.zip)** 包含 `BoneGrab`、`PullAndGrab` 和 `00_ChestMotion`。首次手动安装时将这三个目录直接解压到 `WWMI/Mods`。使用 IMM 时尤其要避免重复安装。新角色模组仍需使用补丁工具。公开版附带空白数据表，骨骼链会在本机生成。

仓库提供[模组文件](mod/)、[单文件补丁工具](WWMI_Setup.py)和[构建脚本](build.py)。在仓库根目录运行 `python build.py`，即可在 `dist/` 生成安装器、运行文件 ZIP 和 SHA-256 校验值。修改运行文件后可用 `python build.py --refresh` 更新内置副本。运行 `python tests/smoke.py` 可在临时目录测试安装包与备份逻辑。

本项目为非官方实验性工具，不含游戏文件或第三方角色模组。使用前请确认适用的游戏及账号规则。反馈问题时请提供版本、扫描状态和复现步骤，并移除个人路径与私有模组文件。
