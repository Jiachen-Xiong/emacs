# Doom Emacs 个人配置（Jiachen-Xiong）

用户是 Vim 编辑风格（以 LazyVim 为标杆），日常环境 Debian 13 + niri + kitty(fish)。
本仓库只含 Doom 的私人配置（本目录下 `init.el`、`config.el`、`packages.el`
及汉化词条表 `which-key-zh.el` / `which-key-zh-modes.el`），
**Doom 本体和几百个插件不在仓库里**，恢复时由第 3 步自动拉取。

已验证环境：Emacs 30.1（Debian 13 包）+ Doom 2.2.4，启动约 0.2s，`doom doctor` 全绿。
LSP 走 eglot：C/C++ 用 clangd，Rust 用 rust-analyzer，均已实测连接成功。

## 先决条件

- Debian/Ubuntu 机器，可以 `apt install`
- 网络能访问 github.com 和 MELPA/GNU ELPA
  - 用户在中国，GitHub 需要 Watt Toolkit 的 hosts 加速，否则直接拒连
- git 可用

## 恢复步骤（全新机器，按顺序执行）

1. 装系统依赖：

   ```bash
   sudo apt install emacs emacs-pgtk git ripgrep fd-find shellcheck discount clangd libvterm-dev
   ```

   - `emacs-pgtk` 提供半透明背景（Wayland 原生），日常用 `emacs-pgtk` 启动；
     `emacs`（GTK 版）作保底，不支持透明

   - `fd-find` 在 Debian 里的可执行文件叫 `fdfind`，若 `fd` 命令不存在，补软链：
     `ln -s "$(command -v fdfind)" ~/.local/bin/fd`
   - Rust 工具链：需要 rustup 装的 stable（含 rust-analyzer，位于 `~/.cargo/bin`），
     没有则 `apt install rust-analyzer` 兜底

2. 克隆 Doom 本体（约 1 分钟）：

   ```bash
   git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
   ```

3. 克隆本配置到 `~/.config/doom`：

   ```bash
   git clone https://github.com/Jiachen-Xiong/emacs ~/.config/doom
   ```

   - 若目标机器上已有 `~/.config/doom`（doom 生成的模板），先挪到别处再克隆

4. 执行 Doom 安装（下载插件，5~10 分钟，勿中断）：

   ```bash
   ~/.config/emacs/bin/doom install --no-env
   ```

5. 装图标字体（Doom 界面图标用，缺失时 which-key/仪表盘会出现方块）：

   ```bash
   emacs --batch -L ~/.config/emacs/.local/straight/build-$(emacs --version | head -1 | grep -o '[0-9]*\.[0-9]*')/nerd-icons \
     -l nerd-icons --eval '(nerd-icons-install-fonts t)'
   ```

   - 如果上面对 `build-*` 的路径推算不对，直接 `ls ~/.config/emacs/.local/straight/build-*/nerd-icons` 找到实际目录替换

6. 装主字体 JetBrainsMono Nerd Font（字体文件不随仓库走，需手动下载）：

   ```bash
   mkdir -p ~/.local/share/fonts/JetBrainsMonoNerdFont
   # 从 https://github.com/ryanoasis/nerd-fonts/releases 下载 JetBrainsMono.zip
   # 解压到上面目录后：
   fc-cache -f
   ```

7. 验证：

   ```bash
   ~/.config/emacs/bin/doom doctor
   ```

   - 期望输出最后一行：`Everything seems fine, happy Emacs'ing!`
   - 若提示缺 shellcheck / markdown：重跑第 1 步

8. 让 `doom` 命令进 PATH（fish 用户）：

   ```bash
   fish_add_path ~/.config/emacs/bin
   ```

## 配置内容说明

- `config.el`
  - `doom-font`：JetBrainsMono Nerd Font，18 号
  - 通过 `(load! "which-key-zh")` 加载全量菜单汉化
- `which-key-zh.el`：`SPC` 领导键菜单**全树中文翻译**（368 条词条，
  覆盖顶层、缓冲区、文件、Git、代码、搜索、窗口、帮助等所有子菜单）
  - 实现方式：`doom-wk-zh-alist` 词条表 + 运行时转成
    `which-key-replacement-alist` 正则规则（锚定整条描述）
  - 覆盖范围不含：magit 面板（transient 菜单，刻意不翻）、
    c/sh 模式（Doom 本就没有局部领导键菜单）
  - 新增翻译：往 `doom-wk-zh-alist` 里加 `("英文描述" . "中文")` 即可
- `which-key-zh-modes.el`：模式局部菜单（`SPC m`）汉化，同样表驱动
  - 覆盖 org（表格/计时/附件/归档/链接等约 130 条）、rust（cargo 系列）、
    markdown（标题/加粗/预览等）、dired（隐藏杂项文件）
  - 语法同上：往 `doom-wk-zh-modes-alist` 加词条；与全局表分开，
    避免通用词（如 "all"）误替换其他菜单
- `init.el` 改动：在默认基础上开启了 `(lsp +eglot)`（LSP 客户端走 eglot）、
  `(cc +lsp)`（C/C++，配 clangd）、`(rust +lsp)`（Rust，配 rust-analyzer）、
  `eshell`、`vterm`（终端）
- `config.el` 还设置了 `vterm-shell` 为 `/usr/bin/fish`（和用户 kitty 里的 shell 一致）
- `packages.el`：Doom 默认，未改
- 编辑风格：Doom 默认 evil（Vim 按键），无需额外设置

### LSP 使用注意

- 打开 C/Rust 文件后，eglot 要等你**按下一次键**才会启动语言服务器
  （Emacs 30 的 `eglot-ensure` 挂在 `post-command-hook` 上，等首个用户命令），
  属正常现象；headless/daemon 下不会自动连接，需模拟一次按键才可测试
- C 项目有 `compile_commands.json`（如 cmake 生成）时补全和跳转更准，没有也能用
- 验证方式：打开 `.c` 文件按任意键，`M-x eglot-events-buffer` 能看到服务器日志

### C/C++ 行为（对齐 nvim）

- 新建 `.c` 文件**不会**自动塞 `#include "<同名>.h"`：
  Doom 的 `file-templates` 模块自带 `__c` 模板，已用
  `(set-file-template! 'c-mode :ignore t)` 关掉（`.h` 的文件头模板保留）
- 在 `{}` 中间回车只留**一个空行**：`electric-pair-open-newline-between-pairs`
  置 nil（默认 t 会多空一行）
- 格式化统一走 clang-format（clangd 内置），规则依次查找项目内 `.clang-format`
  → `~/.clang-format`（本机这份与 nvim 里的 `clang-format` 文件同内容：
  LLVM 风格、4 空格、函数大括号换行）
  - `SPC c f`：手动格式化（覆盖了 Doom 原本不可用的 apheleia 版本）
  - 保存时自动格式化：`before-save-hook` + `eglot-format-buffer`；
    注意 clangd 还没连上时保存不会格式化，按一下键等 LSP 起来即可
- C/C++ **不显示** clangd 行内提示（`format:` 这类参数名）：eglot 连上后主动强制关闭
- C/C++ **关闭 clangd 的 on-type 格式化**：不关的话，输入 `}`/`;` 时 clangd
  会立刻重排，和 smartparens 自动补括号叠加会让 `{}` 里凭空多一行
  （用 advice 拦掉 `eglot-format` 的 on-type 调用；保存时的格式化不受影响）

### 终端使用注意

- `SPC o t` 弹窗 vterm（真终端，里面跑系统 fish，和 kitty 一致）；`SPC o T` 在当前窗口开；
  `SPC o e` 是 eshell（Emacs Lisp 仿 shell，不通 fish 语法，只适合跑简单命令）
- vterm 首次使用会编译 `vterm-module.so`，依赖 `cmake`/`gcc`/`libvterm-dev`；
  提示 "Compile it now?" 时选 y，等它编完即可（本机已预编译过）

## 外观（本机专属细节）

- 主题：`doom-dracula`，配色取自壁纸《上杉绘梨衣-东京塔日落》（暮色玫瑰 #4A303E → #F4D7C8）
- 背景半透明：`alpha-background 90`，让 niri 壁纸透出——**仅 pgtk 版 Emacs 支持**
  （50 太透时打字/重绘明显卡，实测 90 顺滑得多；透明度与顺滑此消彼长）
  （Debian 装 `emacs-pgtk` 包；命令是 `emacs-pgtk`，app-id 也是 `emacs-pgtk`）
- 行距：`line-spacing 0.1`（大字号下不挤）
- 内边距：`internal-border-width 16`（借鉴 nano-emacs 的留白思路）
- 极简 modeline：高度 26 适配 18 号字，隐藏次模式/字数
- 像素级平滑滚动：`pixel-scroll-precision-mode`
- 仪表盘：无字符画横幅（`+dashboard-functions` 去掉 banner）
- 关窗保留现场（实测通过）：
  - 置空 `persp-init-frame-behaviour` 及两个 frame-behaviour-override 变量
  - 移除 `delete-frame-functions`/`server-done-hook` 上的
    `+workspaces-delete-associated-workspace-h`
  - 新窗口一律显示启动页（保留 Doom 默认 `initial-buffer-choice`）；
    关窗不销毁缓冲区，用「最近文件」或 `SPC ,` 切回即可
  - 进程重启后同样回启动页，不自动恢复旧会话（`persp-auto-resume-time` 保持 Doom 默认 `-1`）
- 美化包（`packages.el`，改后需 `doom sync`）：
  `nerd-icons-dired`（dired 文件图标）、`rainbow-delimiters`（括号分层着色）、
  `org-modern`（org 现代排版 + 隐藏强调标记）、`indent-bars`（缩进参考线）
- 工程功能：
  - TODO 树：`magit-todos`（`SPC g g` 状态页的 Todos 段）；`SPC s c` 全项目搜 TODO 标记
  - LSP 行内提示：`eglot-inlay-hints-mode`（C/C++ 不开启，沿用 nvim 侧偏好）
  - surround：`evil-surround`（`ys`/`cs`/`ds`，按 evil 缓冲区自动启用）
  - dired 行号：`dired-mode-hook` 启用相对行号（效仿 Tsoding 截图）
- 议程中文化：`+org-agenda-zh` 中文菜单替换 `SPC n a` / `SPC o A` / 仪表盘「打开日程」；
  `org-agenda-custom-commands` 的 `n` 指令改为「议程与全部待办」
- 预览其他主题：`SPC h t`（consult-theme，方向键实时预览，回车选定）

## 桌面层：和 niri 的集成（当前机器专属，不在本仓库）

改动在 `~/.config/niri/config.kdl`：

- `spawn-at-startup "emacs-pgtk" "--daemon"`：登录即常驻后台守护进程（无窗口）
- `Mod+M` → `spawn "emacsclient" "-c" "-a" ""`：连守护进程开窗口；
  **关窗只断窗口，后台现场保留**，再按 Mod+M 秒回
- `window-rule`：命中 `app-id` 为 `Emacs` / `emacs` / `emacs-pgtk` 时打开即最大化

回滚方法：删掉上述三处后执行 `niri msg action load-config-file`。

改完 `config.el` 重启 Emacs 生效；只有动 `init.el`/`packages.el` 加插件才需要 `doom sync`。

## 笔记工作流（Markdown → ima）

- 笔记目录：`~/notes`，全部是 Markdown（`模板.md` 为格式模板）
- 写：Emacs 里 `SPC .` 打开/新建 `~/notes/YYYY-MM-DD-主题.md`；预览 `M-x markdown-preview`
- 导入 ima：网页版 https://ima.qq.com/（微信扫码）→ 知识库 → 把 `.md` 文件或整个文件夹拖进去；
  ima 官方只有 Windows/Mac 客户端，Linux 只能用网页版或微信小程序
- 写作规范（ima 解析友好）：一条笔记一个主题；标题具体；用 `##` 分小节；
  命令/代码放代码块；结尾写来源链接
- 桌面入口：`~/.local/share/applications/ima.desktop`（fuzzel 里搜 "ima" 打开）

## 日常维护

```bash
cd ~/.config/doom
git add -A && git commit -m "说明" && git push
```

## 注意事项

- 本仓库是**公开**的，不要提交任何 token、密码、私钥
- 中国网络下所有 GitHub 操作前先开 Watt Toolkit
