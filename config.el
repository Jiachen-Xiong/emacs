;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 18))

;; 外观：配色取自壁纸「上杉绘梨衣-东京塔日落」（暮色玫瑰 #4A303E → #F4D7C8）
(setq doom-theme 'doom-dracula)

;; 背景半透明，让 niri 的壁纸透出来（仅 pgtk 版 Emacs 支持）
(when (featurep 'pgtk)
  (add-to-list 'default-frame-alist '(alpha-background . 70)))

;; 大字号下行距稍放开，不挤
(setq-default line-spacing 0.1)

;; ---- 美化：借鉴 nano-emacs / elegant-emacs ----
;; 窗口内边距，给内容留呼吸空间（仅 pgtk 生效）
(when (featurep 'pgtk)
  (add-to-list 'default-frame-alist '(internal-border-width . 16)))

;; 流畅度：默认 0.8MB 的 GC 阈值在 eglot + 自动补全下会频繁卡顿
(setq gc-cons-threshold (* 64 1024 1024))

;; 自动补全弹窗别太灵敏：延迟弹出、至少 2 个字符
(after! corfu
  (setq corfu-auto-delay 0.2
        corfu-auto-prefix 2
        ;; 弹窗出现时预选第一个候选，TAB 直接接受并关闭
        corfu-preselect 'first
        ;; 预选候选后关闭占位预览，避免边打字边被填入
        corfu-preview-current nil
        ;; 输入已与唯一候选完全一致时直接关掉弹窗（默认会留着等第二次 TAB）
        corfu-on-exact-match 'quit)
  ;; RET 一律不插入候选：弹窗开着也直接透传（buffer 里换行、minibuffer 里
  ;; 提交执行），接受候选只用 TAB。否则 minibuffer 里输入 make 会被预选候选
  ;; Makefile 劫持，回车只补全、发不出命令。
  (setq +corfu-want-ret-to-confirm nil)
  ;; Doom 的 map! 把 TAB 绑成 corfu-next（循环候选），而且绑在 evil 插状态
  ;; 对 corfu-map 做的「Auxiliary keymap」副本上；那张副本在按键链里排在
  ;; corfu-map 前面，所以 keymap-set corfu-map 改了也不生效。
  ;; 必须用同样的 map! + :gi 才能覆盖它。GUI 发 <tab>、终端发 TAB(9)，都绑。
  (map! :map corfu-map
        :gi "TAB"   #'corfu-complete
        :gi "<tab>" #'corfu-complete))

;; 补全匹配不区分大小写（obj/OBj 都能补出 OBJS；orderless 智能大小写会挡住混写）
(setq completion-ignore-case t
      orderless-smart-case nil)

;; 极简 modeline：高度适配 18 号字，去掉占位的次要信息
(setq doom-modeline-height 26
      doom-modeline-minor-modes nil
      doom-modeline-enable-word-count nil
      doom-modeline-buffer-file-name-style 'relative-from-project)

;; 像素级平滑滚动
(pixel-scroll-precision-mode 1)
;; 滚动动画/手感（对齐 nvim 的顺滑观感）
(setq pixel-scroll-precision-interpolate-page t     ; PgUp/PgDn 也做插值动画
      pixel-scroll-precision-use-momentum t        ; 滚轮/触控板带惯性
      pixel-scroll-precision-large-scroll-height 40 ; 大跨度滚动也插值
      scroll-conservatively 101                    ; 不突然跳屏重排
      scroll-margin 3                              ; 光标离边留 3 行
      scroll-preserve-screen-position 'always)     ; 翻页后光标保持屏幕位置

;; 仪表盘只要菜单和状态，不要字符画横幅
(setq +dashboard-functions
      '(+dashboard-widget-shortmenu
        +dashboard-widget-footer
        +dashboard-widget-loaded))

;; 关窗保留现场：覆盖 Doom 工作区模块的「帧关闭即销毁工作区」默认行为，
;; 让后台守护进程在窗口关闭后仍持有全部缓冲区和分屏。
(after! persp-mode
  (setq persp-init-frame-behaviour nil
        persp-interactive-init-frame-behaviour-override nil
        persp-emacsclient-init-frame-behaviour-override nil)
  (remove-hook 'delete-frame-functions #'+workspaces-delete-associated-workspace-h)
  (remove-hook 'server-done-hook #'+workspaces-delete-associated-workspace-h))

;; 仪表盘菜单中文化（Doom 默认英文，重定义按钮表）
(setq +dashboard-menu-sections
      '(("最近文件"
         :icon (nerd-icons-faicon "nf-fa-file_text" :face '+dashboard-menu-title)
         :action recentf-open-files)
        ("恢复上次会话"
         :icon (nerd-icons-octicon "nf-oct-history" :face '+dashboard-menu-title)
         :when (cond ((modulep! :ui workspaces)
                      (file-exists-p (expand-file-name persp-auto-save-fname persp-save-dir)))
                     ((require 'desktop nil t)
                      (file-exists-p (desktop-full-file-name))))
         :action doom/quickload-session)
        ("打开日程"
         :icon (nerd-icons-octicon "nf-oct-calendar" :face '+dashboard-menu-title)
         :when (fboundp 'org-agenda)
         :key "SPC o A"
         :action +org-agenda-zh)
        ("打开项目"
         :icon (nerd-icons-octicon "nf-oct-briefcase" :face '+dashboard-menu-title)
         :action projectile-switch-project)
        ("跳到书签"
         :icon (nerd-icons-octicon "nf-oct-bookmark" :face '+dashboard-menu-title)
         :action bookmark-jump)
        ("打开私人配置"
         :icon (nerd-icons-octicon "nf-oct-tools" :face '+dashboard-menu-title)
         :when (file-directory-p doom-user-dir)
         :action doom/open-private-config)
        ("打开帮助文档"
         :icon (nerd-icons-octicon "nf-oct-book" :face '+dashboard-menu-title)
         :action doom/help)))

;; dired 显示文件图标
(use-package! nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

;; SPC e = SPC f f + 回车：find-file 空输入回车拿到的就是 default-directory，
;; 而 find-file 见目录即转 dired，所以等价写法是直接对它调 find-file。
(map! :leader :desc "打开当前目录" "e" (cmd! (find-file default-directory)))

;; ---- 底部命令行（SPC v）----
;; v s：一次性输入，等价于 SPC p !，命令在项目根跑，输出落在回显区。
(map! :leader
      (:prefix ("v" . "命令行")
       :desc "跑一条命令（项目根）" "s" #'projectile-run-shell-command-in-root))

;; 括号按层级着色（写 C/Rust 好看且有用）
(use-package! rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

;; org 现代排版：隐藏强调标记、星号换圆点（借鉴 elegant-emacs）
(use-package! org-modern
  :hook (org-mode . org-modern-mode)
  :config
  (setq org-hide-emphasis-markers t
        org-modern-star 'replace
        org-startup-indented t
        org-ellipsis " ▾"))

;; TODO 树：magit 状态页里列出整个仓库的 TODO/FIXME
(use-package! magit-todos
  :after magit
  :config (magit-todos-mode 1))

;; 快速搜 TODO 标记（项目范围）
(defun +search-todos ()
  "Search TODO/FIXME/HACK/NOTE tags across the project."
  (interactive)
  (consult-ripgrep nil "\\b\\(TODO\\|FIXME\\|HACK\\|XXX\\|NOTE\\)\\b"))
(map! :leader :desc "搜索 TODO 标记" "s c" #'+search-todos)

;; LSP 行内提示（C/C++ 不开，跟 nvim 习惯一致；已开的也强制关掉）
(after! eglot
  (defun +eglot-inlay-hints-maybe ()
    (if (derived-mode-p 'c-mode 'c++-mode 'objc-mode
                        'c-ts-mode 'c++-ts-mode 'java-mode)
        (when (bound-and-true-p eglot-inlay-hints-mode)
          (eglot-inlay-hints-mode -1))
      (eglot-inlay-hints-mode 1)))
  (add-hook 'eglot-managed-mode-hook #'+eglot-inlay-hints-maybe)

  ;; clangd 的 on-type 格式化会在输入 }/; 时立即重排，
  ;; 和 smartparens 自动补括号叠加会在 {} 里多出空行；C/C++ 关掉
  (defun +cc-ignore-on-type-format-a (orig &rest args)
    (if (and (nth 2 args)
             (derived-mode-p 'c-mode 'c++-mode 'objc-mode
                             'c-ts-mode 'c++-ts-mode))
        nil
      (apply orig args)))
  (advice-add #'eglot-format :around #'+cc-ignore-on-type-format-a)

  ;; Makefile 的 LSP：复用 nvim 侧 mason 安装的 autotools-language-server
  (add-to-list 'eglot-server-programs
               '(makefile-mode
                 . ("/home/sovkos/.local/share/nvim/mason/bin/autotools-language-server")))
  ;; eglot 连接后会往 CAPF 里塞自己的（对 Makefile 永远零结果），
  ;; 重新初始化把我们自己的补全链装回去
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (derived-mode-p 'makefile-mode)
                (+makefile-init-completion)))))

;; Makefile 补全：内置 CAPF 靠 makefile-pickup-everything 收集的宏/目标表，
;; 进缓冲区先收集一遍；eglot 的 CAPF 在此模式下永远零结果，会挡住内置补全，
;; 所以从链里摘掉（诊断/悬停不受影响）。
;; 注意：这段必须放在 (after! eglot ...) 外面。eglot 是懒加载的，不开 C 文件
;; 时它不加载，写在 after! 里的 hook 就永远挂不上，补全整体失效。
(defun +makefile-mark-pickup-stale (&rest _)
  "打字改动过就把宏/目标表标脏。
内置的 makefile-completions-at-point 只读现成的 makefile-macro-table，
而 makefile-need-macro-pickup 仅在 makefile-insert-macro 等命令里复位，
所以正常敲进去的新宏（如 OBJH = head.h）永远进不了候选。"
  (setq makefile-need-macro-pickup t
        makefile-need-target-pickup t))

(defun +makefile-completions-at-point ()
  "重扫宏/目标后再补全；没标脏时 pickup 自己直接返回，几乎零开销。"
  (makefile-pickup-macros)
  (makefile-pickup-targets)
  (when-let ((capf (makefile-completions-at-point)))
    (pcase-let ((`(,beg ,_end ,_table . ,plist) capf))
      ;; make-mode 认定行首补出来的是目标，:exit-function 会硬追一个 ":"；
      ;; 补的是宏名（写 OBJH = ... 这种定义行）时把它吞掉。$( 里仍走原逻辑。
      (let ((old (plist-get plist :exit-function))
            (macros (mapcar #'car makefile-macro-table))
            (targets (mapcar #'car makefile-target-table))
            (in-macro-ref (memq (char-before beg) '(?\( ?\{))))
        (when old
          (plist-put plist :exit-function
                     (lambda (str status)
                       (unless (and (not in-macro-ref)
                                    (member str macros)
                                    (not (member str targets)))
                         (funcall old str status))))))
      (append (list beg (nth 1 capf) (nth 2 capf)) plist))))

(defun +makefile-init-completion ()
  ;; 目录文件名也当补全目标，但只在真正的文件缓冲区开：pickup 内部用
  ;; buffer-file-name，非文件缓冲区里打开会直接报 stringp nil。
  (setq-local makefile-pickup-everything-picks-up-filenames-p
              (and buffer-file-name t))
  (makefile-pickup-everything nil)
  (add-hook 'after-change-functions #'+makefile-mark-pickup-stale nil t)
  (setq-local completion-at-point-functions
              (list #'cape-file
                    #'+makefile-completions-at-point
                    #'cape-dabbrev)))
(add-hook 'makefile-mode-hook #'+makefile-init-completion)
;; Doom +eglot 不会自动给 makefile 起 LSP，需自己挂 hook
(add-hook 'makefile-mode-hook #'eglot-ensure)

;; 成对括号中间回车不再额外插一行（默认 t，会多空一行）
(setq-default electric-pair-open-newline-between-pairs nil)

;; flycheck 气泡：Doom 在 flycheck-mode 启动时用 +syntax-init-popups-h 打开
;; flycheck-popup-tip；半透明下气泡背景不可见，看起来像错误行下多出一片空行。
;; 配置加载时就把 Doom 的 hook 拆掉，并在每个 flycheck 缓冲区关掉气泡、改用回显区。
(defun +flycheck-no-popup-tip-h ()
  (when (bound-and-true-p flycheck-popup-tip-mode)
    (flycheck-popup-tip-mode -1))
  (setq-local flycheck-display-errors-function
              #'flycheck-display-error-messages))

(remove-hook 'flycheck-mode-hook #'+syntax-init-popups-h)
(add-hook 'flycheck-mode-hook #'+flycheck-no-popup-tip-h 'append)
(setq flycheck-display-errors-function #'flycheck-display-error-messages)

;; C/C++ 行为对齐 nvim（LazyVim + clang-format）
(defun +cc-format-buffer ()
  "用 clangd 自带的 clang-format 格式化缓冲区（遵循 .clang-format）。"
  (interactive)
  (if (and (fboundp 'eglot-managed-p) (eglot-managed-p))
      (eglot-format-buffer)
    (user-error "clangd 未连接，先随便按个键让 LSP 启动")))

(defun +cc-format-before-save ()
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (eglot-format-buffer)))

(defun +cc-setup ()
  ;; 在 {} 中间回车时只留一个空行（electric-pair 默认会多插一行）
  (setq-local electric-pair-open-newline-between-pairs nil)
  ;; 保存时自动格式化，规则吃 ~/.clang-format 或项目内 .clang-format
  (add-hook 'before-save-hook #'+cc-format-before-save nil t))

(add-hook 'c-mode-common-hook #'+cc-setup)
(add-hook 'c-ts-mode-hook #'+cc-setup)
(map! :leader :desc "格式化（clang-format）" "c f" #'+cc-format-buffer)

;; 新建 .c 文件不再自动塞 #include "<同名>.h"（Doom 的 __c 模板）
(set-file-template! 'c-mode :ignore t)

;; 缩进参考线（类似 nvim 的 indent-blankline）
(use-package! indent-bars
  :hook (prog-mode . indent-bars-mode)
  :config
  (setq indent-bars-color '(highlight :face-bg nil :blend 0.25)
        indent-bars-pattern "."
        indent-bars-width-frac 0.15))

;; vim 的 surround（ys/cs/ds 包裹、替换、删除括号引号）
(after! evil
  (require 'evil-surround nil t)
  (add-hook 'evil-local-mode-hook #'evil-surround-mode))

;; dired 也显示行号（相对行号，跟 Tsoding 截图一致）
(add-hook 'dired-mode-hook #'display-line-numbers-mode)


;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. (doom-theme 在上方外观区块设置)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; which-key 全量汉化，词条表在同目录 which-key-zh.el
(load! "which-key-zh")
;; 模式局部菜单（SPC m）汉化，词条表在 which-key-zh-modes.el
(load! "which-key-zh-modes")

;; vterm 里用系统 fish，和 kitty 里一致
(after! vterm
  (setq vterm-shell "/usr/bin/fish"))

;; 中文议程菜单：替换 org 内置英文调度器（SPC n a / SPC o A / 仪表盘“打开日程”）
(setq org-agenda-custom-commands
      '(("n" "议程与全部待办" ((agenda "") (alltodo "")))))

(defun +org-agenda-zh ()
  "中文 org 议程菜单。"
  (interactive)
  (let* ((choices '(("a  本周/今日议程" . week)
                    ("t  全部待办条目" . todos)
                    ("n  议程 + 全部待办" . both)
                    ("m  按标签/属性查询" . tags)
                    ("s  关键字搜索" . search)
                    ("?  :FLAGGED: 条目" . flagged)
                    ("#  卡住的项目" . stuck)))
         (pick (cdr (assoc (completing-read "议程命令: " (mapcar #'car choices))
                           choices))))
    (pcase pick
      ('week (org-agenda-list))
      ('todos (org-todo-list))
      ('both (org-agenda nil "n"))
      ('tags (org-tags-view))
      ('search (org-search-view))
      ('flagged (org-tags-view nil "FLAGGED"))
      ('stuck (org-agenda-list-stuck-projects)))))

;; 议程菜单按键：不必等 org 加载，否则仪表盘渲染时查不到快捷键
(map! :leader :desc "议程菜单" "n a" #'+org-agenda-zh)
(map! :leader :desc "议程菜单" "o A" #'+org-agenda-zh)

;; 新窗口一律回启动页（保留 Doom 默认 initial-buffer-choice）；
;; 旧缓冲区仍在后台，可从最近文件或切换缓冲区回去。

;; evil 标记可视化：m a 设的 mark 显示在左侧边栏（margin），不挤动正文。
;; 现成插件只能画在正文字符串里（会右移该行），所以自己画。
(defvar +evil-marks--overlays nil)
(make-variable-buffer-local '+evil-marks--overlays)
(defvar +evil-marks--last-sig nil)
(make-variable-buffer-local '+evil-marks--last-sig)

(defface +evil-marks-face
  '((t :foreground "#ff79c6" :weight bold))
  "Face for evil marks shown in the left margin.")

(defun +evil-marks--collect ()
  "收集当前缓冲区里的标记，返回 ((行首位置 . 字母串) ...)。"
  (let ((table (make-hash-table :test 'eql))
        result)
    (dolist (alist (list evil-markers-alist (default-value 'evil-markers-alist)))
      (dolist (pair alist)
        (let ((char (car pair))
              (m (cdr pair)))
          (when (and (markerp m)
                     (not (memq char '(?\[ ?\] ?^)))
                     (eq (marker-buffer m) (current-buffer)))
            (let ((pos (marker-position m)))
              (when pos
                (let ((bol (save-excursion
                             (goto-char pos)
                             (line-beginning-position))))
                  (push char (gethash bol table)))))))))
    (maphash (lambda (bol chars)
               (let ((letters (apply #'string (sort chars #'<))))
                 (push (cons bol (substring letters 0 (min 2 (length letters))))
                       result)))
             table)
    (sort result (lambda (a b) (< (car a) (car b))))))

(defun +evil-marks--set-margin (width)
  (unless (eql left-margin-width width)
    (setq-local left-margin-width width)
    (dolist (win (get-buffer-window-list (current-buffer) nil t))
      (set-window-margins win width (or (cdr (window-margins win)) 0)))))

(defun +evil-marks--render ()
  (let ((entries (+evil-marks--collect)))
    (unless (equal entries +evil-marks--last-sig)
      (setq +evil-marks--last-sig entries)
      (mapc #'delete-overlay +evil-marks--overlays)
      (setq +evil-marks--overlays nil)
      (dolist (entry entries)
        (let ((ov (make-overlay (car entry) (car entry))))
          (overlay-put ov 'before-string
                       (propertize " " 'display
                                   `((margin left-margin)
                                     ,(propertize (cdr entry)
                                                  'face '+evil-marks-face))))
          (push ov +evil-marks--overlays)))
      (+evil-marks--set-margin (if entries 2 0)))))

(defun +evil-marks--clear ()
  (mapc #'delete-overlay +evil-marks--overlays)
  (setq +evil-marks--overlays nil
        +evil-marks--last-sig nil)
  (+evil-marks--set-margin 0))

(defun +evil-marks--refresh ()
  (when (bound-and-true-p evil-local-mode)
    (+evil-marks--render)))

(define-minor-mode +evil-marks-mode
  "Show evil marks in the left margin."
  :global t
  :group 'evil
  (if +evil-marks-mode
      (progn
        (add-hook 'post-command-hook #'+evil-marks--refresh)
        (dolist (buf (buffer-list))
          (with-current-buffer buf
            (when (bound-and-true-p evil-local-mode)
              (+evil-marks--render)))))
    (remove-hook 'post-command-hook #'+evil-marks--refresh)
    (dolist (buf (buffer-list))
      (with-current-buffer buf
        (+evil-marks--clear)))))

(+evil-marks-mode 1)
