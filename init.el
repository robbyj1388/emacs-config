;; instead of this init file
;; When you do automatic config changing, put the changes in custom.el
;; Change
(setq custom-file
      (expand-file-name "custom.el" user-emacs-directory))

(when (file-exists-p custom-file)
  (load custom-file))

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(require 'use-package)

;; Tell use-package to utilize straight.el natively by default
(setq straight-use-package-by-default t)
(setq use-package-compute-statistics t)
(setq straight-check-for-modifications '(find-when-checking))
(setq straight-vc-git-default-clone-depth 1) 
;; Hide the asynchronous byte-compilation warning buffers completely
(setq native-comp-async-report-warnings-errors 'silent)


;; Use the built-in org mode feature rather than cloning a raw git repo
(use-package org
  :straight (:type built-in)
  :config
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t))))

  ;; moves backup files to .emacs.d/tmp/backups
  (setq backup-directory-alist
        `(("." .
           ,(expand-file-name "tmp/backups/" user-emacs-directory))))

  ;; auto-saves
  (make-directory (expand-file-name "tmp/auto-saves/" user-emacs-directory) t)
  (setq auto-save-list-file-prefix
        (expand-file-name "tmp/auto-saves/sessions/" user-emacs-directory)
        auto-save-file-name-transforms
        `((".*" ,(expand-file-name "tmp/auto-saves/" user-emacs-directory) t)))

  (use-package no-littering)

  (use-package which-key
    :defer nil
    :diminish which-key-mode
    :config (which-key-mode)
    :custom
    (which-key-idle-delay 0.5))

(use-package ace-window
  :ensure t
  :bind
  ("C-a" . ace-window)
  :custom
  (aw-dispatch-always t)
  (aw-keys '(?1 ?2 ?3 ?4 ?5 ?6 ?7 ?8 ?9))
  :config
  ;; Ensure tabs is turned on globally
  (tab-bar-mode 1))

;; Ensure the background dependencies are installed first
(use-package websocket :ensure t)
(use-package ghub :ensure t)

(use-package grip-mode
  :ensure t
  :after (websocket ghub) ; Ensures dependencies load first
  :hook (markdown-mode . grip-mode)
  :config
  (setq grip-update-after-change t))

(use-package org-markdown-preview
  :straight (:repo "KarimAziev/org-markdown-preview"
             :type git
             :host github
             :files ("*.el" "*.html"))
  :commands (org-markdown-preview-mode))

(use-package pdf-tools
  :ensure t
  :magic ("%PDF" . pdf-view-mode)
  :config
  (pdf-tools-install :no-query)
  (add-hook 'pdf-view-mode-hook (lambda () 
                                  (auto-revert-mode 1)
                                  (display-line-numbers-mode -1))))

  (use-package tablist
    :ensure t
    :hook (tabulated-list-mode . tablist-minor-mode))

  (use-package helpful
    :commands (helpful-callable helpful-variable helpful-command helpful-key))

  (setq inhibit-splash-screen t)    ; No splash screen.
  (setq inhibit-startup-message t)  ; No startup message.

  (setq frame-title-format "Robby Emacs")

  (scroll-bar-mode -1)          ; Disable visual scrolbar
  (tool-bar-mode -1)            ; Disable the toolbar
  (tooltip-mode -1)             ; Disable tooltips
  (fringe-mode '(1 . 1))        ; Sets frame to a minimum of one character
  (menu-bar-mode  -1)           ; Disable the menu bar

  (setq ring-bell-function 'ignore) ; Turn off bell/screen flash

  (setq-default fill-column 80)
  (add-hook 'prog-mode-hook 'display-line-numbers-mode)

  (column-number-mode)                 ; Adds column number to mode line
  (global-display-line-numbers-mode t) ; Adds line numbers
  (add-hook 'prog-mode-hook 'display-line-numbers-mode)

  (setopt display-fill-column-indicator-column 80)
  (add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

  ;; Disable line numbers for some modes
  (dolist (mode '(org-mode-hook
                  vterm-mode-hook
                  term-mode-hook
                  shell-mode-hook
                  eshell-mode-hook))
    (add-hook mode (lambda () (display-line-numbers-mode 0))))

  (use-package modus-themes
    :ensure t
    :demand t
    :custom
    (modus-themes-common-palette-overrides
     '((fg-region unspecified)        ;; highlight not change underlying style 
       (fg-paren-match (extrabold)))) ;; matching parenthesis are bolded

    ;; changes the highlighting of completions
    (modus-themes-completions '((matches . (bold))
                                (selection . (extrabold italic))))

    ;; adds bold to some syntax elements
    (modus-themes-bold-constructs t)
    (modus-themes-italic-constructs t)
    :config
    (load-theme 'modus-vivendi-deuteranopia))

  (use-package rainbow-delimiters
    :defer t
    :hook (prog-mode . rainbow-delimiters-mode))

  (use-package doom-modeline   
    :ensure t   
    :init (doom-modeline-mode 1)   
    :custom 
    (doom-modeline-height 25)      ; Increases the overall height of the modeline bar
    (doom-modeline-icon-scale 1.0) ; Scales the icon size relative to the font (try 0.9 or 1.1 if needed)
    (doom-modeline-v-adjust 0.05)) ; Adjusts vertical position to push text away from icons

  (use-package spacious-padding
    :config
    (spacious-padding-mode 1))

(setq-default indent-tabs-mode nil) ; Always use spaces for tabs indentation
(setq-default tab-width 2)

(defun disable-tabs () (setq indent-tabs-mode nil))
(defun enable-tabs ()
  (local-set-key (kbd "TAB") 'tab-to-tab-stop)
  (setq indent-tabs-mode t)
  (setq tab-width 4))

(add-hook 'prog-mode-hook 'disable-tabs)
(add-hook 'makefile-mode-hook 'enable-tabs)

(setq-default electric-indent-inhibit t)
(setq backward-delete-char-untabify-method 'hungry)

(use-package marginalia
  :ensure t
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode))

  (electric-pair-mode 1)

  ;; Region wraps
  (with-eval-after-load 'evil
    (evil-define-key 'visual 'electric-pair-mode-map
      (kbd "C-{") 'insert-pair)
    (evil-define-key 'visual 'electric-pair-mode-map
      (kbd "C-<") 'insert-pair)
    (evil-define-key 'visual 'electric-pair-mode-map
      (kbd "C-(") 'insert-pair)
    (evil-define-key 'visual 'electric-pair-mode-map
      (kbd "C-\"") 'insert-pair)
    (evil-define-key 'visual 'electric-pair-mode-map
      (kbd "M-[") 'insert-pair))

;;;; Direct all buffers to open in a dedicated workspace tab automatically
;;
;;(setq display-buffer-alist
;;      `(;; Add buffers to EXCLUDE here
;;        (,(rx (or "*Messages*" "*Warnings*" "*Errors*" "vscod-vterm-window" "*Process List*")) . (nil))
;;        
;;        ;; Open everything else in a new tab
;;        (".*" . (display-buffer-in-new-tab (reusable-frames . t)))))

;; Prevent emacs from resizing windows unevenly across actions
(customize-set-variable 'even-window-sizes nil)

(setq tab-bar-new-tab-choice "*scratch*"   ; New tabs start fresh with a scratch pad
      tab-bar-tab-hints nil)               ; Hides numbers so the bar stays tidy

(use-package flyspell
  :defer t
  :hook
  (text-mode . flyspell-mode)
  (prog-mode . flyspell-prog-mode)
  :custom 
  (ispell-extra-args '("--lang=en_US")))

(use-package yasnippet
  :ensure t
  :hook ((text-mode
          prog-mode
          conf-mode
          snippet-mode) . yas-minor-mode-on))

;; Sample Snippets
(use-package yasnippet-snippets
  :after yasnippet)

;; Vim keybindings
(use-package evil
  :init
  (setq evil-undo-system 'undo-redo)
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-want-C-i-jump nil)
  :config
  (evil-mode 1)
  (define-key evil-insert-state-map (kbd "C-g") 'evil-normal-state)
  (define-key evil-insert-state-map (kbd "C-h") 'evil-delete-backward-char-and-join)

  ;; Use visual line motions even outside of visual-line-mode buffers
  (evil-global-set-key 'motion "j" 'evil-next-visual-line)
  (evil-global-set-key 'motion "k" 'evil-previous-visual-line)

  (evil-set-initial-state 'messages-buffer-mode 'normal)
  (evil-set-initial-state 'dashboard-mode 'normal))

;; Turn non-evil vim buffers to evil vim buffers
(use-package evil-collection
  :after evil
  :demand t
  :custom
  (evil-collection-repl-submit-state 'insert)
  :config
  (evil-collection-init))

  (global-set-key (kbd "C-+") 'text-scale-increase)
  (global-set-key (kbd "C--") 'text-scale-decrease)
  (global-set-key (kbd "C-_") 'text-scale-decrease) ; I keep accidentally undoing

;; Tmux style prefix setup
(define-prefix-command 'tmux-prefix-map)

;; C-a c -> Open New Tab
(define-key 'tmux-prefix-map (kbd "c") 'tab-duplicate) 

;; C-a n -> Next Tab
(define-key tmux-prefix-map (kbd "n") 'tab-next) 
;; C-a p -> Previous Tab
(define-key tmux-prefix-map (kbd "p") 'tab-previous)

;; Fire ace window if you double tap C-a
(define-key tmux-prefix-map (kbd "C-a") 'ace-window)

;; C-a to point to this new map
(global-set-key (kbd "C-a") tmux-prefix-map)

(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

(use-package vertico
  :bind (:map vertico-map
              ("C-j" . 'vertico-next)
              ("C-k" . 'vertico-previous))
  :custom
  (vertico-resize nil)             ;; Grow and shrink the Vertico mini-buffer
  (vertico-cycle t)                ;; Enable cycling for `vertico-next/previous`
  (context-menu-mode t)
  ;;(enable-recursive-minibuffers t) ;; Allow for minibuffers in existing minibuffers
  :init
  (vertico-mode))

;; Persist history over Emacs restarts.
(use-package savehist
  :init
  (savehist-mode))

;; Make minibuffer appear at center of screen
;; Causing slowness?
;;(use-package vertico-posframe
;;  :after vertico
;;  :custom
;;  ;; Keep the popup reasonably small
;;  (vertico-posframe-height 15)
;;  (vertico-posframe-min-height 1)
;;  (vertico-posframe-border-width 1)
;;  :config
;;  (vertico-posframe-mode 1))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package all-the-icons-completion
  :after (marginalia all-the-icons)
  :hook (marginalia-mode . all-the-icons-completion-marginalia-setup)
  :init
  (all-the-icons-completion-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil) ;; Disable defaults, use our settings
  (completion-pcm-leading-wildcard t)) ;; Emacs 31: partial-completion behaves like substringing

(use-package consult)

(use-package embark
  :bind
  (("C-." . embark-act)
   ("M-." . embark-dwim)
   ("C-h B" . embark-bindings))
  :custom
  (embark-quit-after-action nil)
  :config
  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none))))

  )

;; Consult with Embark
(use-package embark-consult
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-quit-at-boundary nil)
  (corfu-quit-no-match nil)
  :bind (("C-/" . completion-at-point)
         :map corfu-map
         ("C-j" . corfu-next)
         ("C-k" . corfu-previous))
  :init
  (global-corfu-mode)
  (corfu-history-mode))

  (defun dasker/org-faces ()
;;    (set-face-attribute 'org-todo nil :height 0.7)
;;    (set-face-attribute 'org-done nil :height 0.7)
;;    ;;(set-face-attribute 'org-headline-done nil :foreground nil)
;;    (set-face-attribute 'org-tag nil :height 0.7)
;;    (set-face-attribute 'org-priority nil :height 0.7)
;;    (set-face-attribute 'org-block-begin-line nil :height 0.7)
;;    (set-face-attribute 'org-block-end-line nil :height 0.7)
;;    (modus-themes-with-colors
;;     (set-face-attribute 'org-hide nil :foreground bg-main :background bg-main))
;;
;;    (set-face-attribute 'org-level-1 nil :height 1.4)
;;    (set-face-attribute 'org-level-2 nil :height 1.3)
;;    (set-face-attribute 'org-level-3 nil :height 1.2)
;;    (set-face-attribute 'org-level-4 nil :height 1.1)
;;    (set-face-attribute 'org-level-5 nil :height 1.1)
;;    (set-face-attribute 'org-level-6 nil :height 1.1)
;;    (set-face-attribute 'org-level-7 nil :height 1.1)
;;    (set-face-attribute 'org-level-8 nil :height 1.1)
;;    (set-face-attribute 'org-block nil
;;                        :foreground nil :inherit '(fixed-pitch default))
;;    (set-face-attribute 'org-code nil :inherit '(shadow fixed-pitch default))
;;    (set-face-attribute 'org-verbatim nil
;;                        :inherit '(shadow fixed-pitch))
;;    (set-face-attribute 'org-special-keyword nil
;;                        :inherit '(font-lock-comment-face fixed-pitch))
;;    (set-face-attribute 'org-meta-line nil
;;                        :inherit '(font-lock-comment-face fixed-pitch))
;;    (set-face-attribute 'org-checkbox nil :inherit 'fixed-pitch)
;;    (set-face-attribute 'org-table nil :inherit '(shadow fixed-pitch))
;;    (set-face-attribute 'org-formula nil :inherit 'fixed-pitch)
;;    (set-face-attribute 'org-document-info-keyword nil
;;                        :inherit '(shadow fixed-pitch))
;;    (set-face-attribute 'org-document-title nil
;;                        :weight 'bold :height 1.8)
;;    (require 'org-indent)
;;    (set-face-attribute 'org-indent
;;                        nil :inherit '(org-hide fixed-pitch))
;;    (require 'org-faces)
;;    (set-face-attribute 'org-latex-and-related nil :inherit 'fixed-pitch)
;;    (setq org-todo-keyword-faces
;;          '(("PROGRESS" . (:inherit (warning org-todo)))
;;            ("WAITING" . (:inherit (shadow org-todo)))))
    )

;;  (defun dasker/org-mode-setup ()
;;    (org-indent-mode 1)
;;    (variable-pitch-mode 1)
;;    (auto-fill-mode 0)
;;    (visual-line-mode 1)
;;    (setq evil-auto-indent nil))
;;
;;  (use-package org
;;    :hook ((org-mode . dasker/org-mode-setup)
;;           ;; inhibits the auto pairing of '<' characters
;;           (org-mode . (lambda () 
;;                         (setq-local electric-pair-inhibit-predicate
;;                                     '(lambda (c)
;;                                        (if (char-equal c 60) t nil))))))
;;    :custom
;;    ;; Basic
;;    (undo-limit 50000)                   ;; lower undo-limit for performance
;;    (org-list-allow-alphabetical 1)      ;; allow alphabetical lists
;;    (org-startup-with-inline-images 1)   ;; show images on startup
;;    (org-hide-emphasis-markers t)        ;; hide the emphasis markers
;;    (org-hide-leading-stars t)          ;; hide the leading stars of heading
;;    (org-ellipsis " ")                   ;; folded indicator
;;    (org-pretty-entities t)              ;; utf8 characters in entities
;;    (org-startup-folded 'fold)           ;; start with evertyhing folded 
;;    (org-fold-catch-invisible-edits 'show-and-error)
;;    (org-catch-invisible-edits 'show-and-error)
;;    (org-special-ctrl-a/e t)
;;    (org-insert-heading-respect-content t)
;;
;;    ;; src blocks
;;    (org-edit-src-content-indentation 0) ;; no spaces at start of src block
;;    (org-src-fontify-natively t)         ;; use native fonts
;;    (org-src-tab-acts-natively t)        ;; take tab back
;;    (org-latex-src-block-backend 'engraved) ;; typesetting src blocks latex
;;
;;    ;; Task
;;    (org-log-done 'time)      ;; log time when done with a task
;;    (org-log-into-drawer t)   ;; log into a drawer so I can hide it
;;    (org-lowest-priority ?C)  ;; lowest prioirty for task is C
;;    (org-default-priority ?B) ;; default priority is B
;;    (org-todo-keywords        ;; adds different todo keywords
;;     '((sequence
;;        "TODO(t)" "PROGRESS(p)" "WAITING(w)"
;;        "|"
;;        "DONE(d)")))
;;    (org-priority-faces
;;     '((?A . (:inherit (bold org-priority)))
;;       (?B . (:inherit (org-priority)))
;;       (?C . (:inherit (shadow org-priority)))))
;;
;;    ;; Tags
;;    (org-tags-column 0)     ;; put tags right after header
;;    (org-auto-align-tags 1) ;; align tags automatically
;;    (org-tag-alist '(("idea" . ?i)
;;                     ("research" . ?r)
;;                     (:startgroup . nil)
;;                     ("personal" . ?p)
;;                     ("work" . ?w)
;;                     (:endgroup . nil)))
;;
;;    ;; Org Agenda
;;    (org-agenda-start-with-log-mode t) ;; start agenda in log mode
;;    (org-agenda-files                  ;; where to find agenda files
;;     '("~/orgfiles/refile.org"
;;       "~/orgfiles/ideas.org"
;;       "~/orgfiles/work.org"
;;       "~/orgfiles/personal.org"))
;;    (org-agenda-start-on-weekday 0)    ;; start on sunday
;;    (org-agenda-window-setup 'current-window)
;;
;;    ;; LaTeX
;;    (org-latex-compiler "lualatex")   ;; use lualatex to export
;;    (org-highlight-latex-and-related  ;; latex hl
;;     '(native latex script entities))
;;  
;;    ;; Capture
;;    (org-refile-targets
;;     '((org-agenda-files . (:level 1))))
;;    (org-refile-use-outline-path 'file)
;;    (org-capture-templates
;;     '(("t" "Tasks")
;;       ("tt" "Task" entry (file "~/orgfiles/refile.org")
;;        "* TODO %?\n %U\n %i" :empty-lines 1)
;;       ("tw" "Work Task" entry (file "~/orgfiles/work.org")
;;        "* TODO %? :work:\n %U\n %i" :empty-lines 1)
;;       ("tp" "Personal Task" entry (file "~/orgfiles/personal.org")
;;        "* TODO %? :personal:\n %U\n %i" :empty-lines 1)
;;       ("tr" "Research Task" entry (file "~/orgfiles/research.org")
;;        "* TODO %? :research:\n %U\n %i" :empty-lines 1)
;;       ("i" "Idea")
;;       ("ii" "Idea" entry (file "~/orgfiles/ideas.org")
;;        "* TODO %? :idea:\n %U\n %i" :empty-lines 1)
;;       ("ir" "Research Idea" entry (file "~/orgfiles/research.org")
;;        "* TODO %? :research:idea:\n %U\n %i" :empty-lines 1)))
;;  
;;    :config
;;    (dasker/org-faces)
;;    (add-hook 'modus-themes-after-load-theme-hook #'dasker/org-faces)
;;    (add-to-list 'org-link-frame-setup '(file . find-file))
;;    (require 'ox)
;;    (add-to-list 'org-latex-classes
;;                 '("extarticle" "\\documentclass{extarticle}"
;;                   ("\\section{%s}" . "\\section*{%s}")
;;                   ("\\subsection{%s}" . "\\subsection*{%s}")
;;                   ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
;;                   ("\\paragraph{%s}" . "\\paragraph*{%s}")
;;                   ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))
;;    (setq org-image-actual-width nil)
;;    (with-eval-after-load 'ox-html
;;      (setq org-html-htmlize-output-type nil))
;;    )

(use-package org-auto-tangle
  :defer t
  :hook (org-mode . org-auto-tangle-mode))

  (use-package evil-org
    :after org
    :hook (org-mode . (lambda () evil-org-mode))
    :config
    (require 'evil-org-agenda)
    (evil-org-agenda-set-keys))

(use-package citar
  :after all-the-icons
  :custom
  (org-cite-global-bibliography '("~/orgfiles/refs/Orged.bib"
                                  "~/Documents/cv/content/me.bib"))
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar)
  (citar-bibliography org-cite-global-bibliography)
  (citar-notes-paths '("~/orgfiles/refs/notes/"))
  :hook
  (LaTeX-mode . citar-capf-setup)
  (org-mode . citar-capf-setup)
  :config
  (defvar citar-indicator-files-icons
    (citar-indicator-create
     :symbol (all-the-icons-faicon
              "file-o"
              :face 'all-the-icons-green
              :v-adjust -0.1)
     :function #'citar-has-files
     :padding "  " ; need this because the default padding is too low for these icons
     :tag "has:files"))

  (defvar citar-indicator-links-icons
    (citar-indicator-create
     :symbol (all-the-icons-octicon
              "link"
              :face 'all-the-icons-orange
              :v-adjust 0.01)
     :function #'citar-has-links
     :padding "  "
     :tag "has:links"))

  (defvar citar-indicator-notes-icons
    (citar-indicator-create
     :symbol (all-the-icons-material
              "speaker_notes"
              :face 'all-the-icons-blue
              :v-adjust -0.3)
     :function #'citar-has-notes
     :padding "  "
     :tag "has:notes"))

  (defvar citar-indicator-cited-icons
    (citar-indicator-create
     :symbol (all-the-icons-faicon
              "circle-o"
              :face 'all-the-icons-green)
     :function #'citar-is-cited
     :padding "  "
     :tag "is:cited"))

  (setq citar-indicators
        (list citar-indicator-files-icons
              citar-indicator-links-icons
              citar-indicator-notes-icons
              citar-indicator-cited-icons)))

(use-package citar-embark
  :after (citar embark)
  :no-require
  :config (citar-embark-mode))

  (use-package org-modern 
    :hook ((org-mode . org-modern-mode)
	   (org-agenda-finalize . org-modern-agenda))
    :custom
      (org-modern-keyword nil)
      (org-modern-priority nil)
      (org-modern-tag nil)
      (org-modern-timestamp nil)
      (org-modern-todo nil)
      (org-modern-table nil)
      (org-modern-block-name nil)
      (org-modern-block-fringe nil)

      ;; Agenda Styling
      (org-agenda-tags-column 0)
      (org-agenda-block-separator ?-))

  (with-eval-after-load 'org
    (require 'org-tempo)

    ;; Added one at a time
    (add-to-list 'org-structure-template-alist
                 '("el" . "src emacs-lisp"))
    (add-to-list 'org-structure-template-alist
                 '("jv" . "src java")))

  (use-package engrave-faces
    :after org)

  (with-eval-after-load 'org
    (setq org-src-preserve-indentation t)
    (org-babel-do-load-languages
     'org-babel-load-languages
     '((emacs-lisp . t)
       (java . t)
       (latex . t)
       (python . t)
       (makefile . t)
       (C . t)))
    (setq org-confirm-babel-evaluate nil)
    (setq org-babel-python-command "python3"))

;; Configure window splitting behavior globally
(setq split-height-threshold nil)
(setq split-width-threshold 80)

;; Silence revert prompts globally
(setq auto-revert-use-notify nil)
(setq revert-without-query '(".pdf"))

;; Auto scaling
(defun my/pdf-view-fit-width-always ()
  "Force the PDF to fit to window width securely."
  (when (derived-mode-p 'pdf-view-mode)
    (pdf-view-fit-width-to-window)))

;; Add the scaling rule to pdf-tools rendering cycles
(add-hook 'pdf-view-after-change-page-hook #'my/pdf-view-fit-width-always)

;; Lowercase M-o: Instant Window Toggle (No compilation, targeted split)
(defun my/org-pdf-quick-toggle-window ()
  "Instantly show or hide the current file's PDF buffer split without compiling."
  (interactive)
  (when (and (eq major-mode 'org-mode) (buffer-file-name))
    (let* ((pdf-file (concat (file-name-sans-extension (buffer-file-name)) ".pdf"))
           (pdf-buf (get-file-buffer pdf-file))
           (pdf-win (and pdf-buf (get-buffer-window pdf-buf))))
      
      (if pdf-win
          ;; If visible, hide it away (the buffer stays open in memory)
          (delete-window pdf-win)
        
        ;; If hidden, pull the existing buffer up using a dynamically scoped rule
        (let* ((target-buf (find-file-noselect pdf-file))
               ;; Dynamically apply the right-split rule ONLY to this exact file string
               (display-buffer-alist (cons `(,(regexp-quote pdf-file)
                                             (display-buffer-in-side-window)
                                             (side . right)
                                             (slot . 0)
                                             (window-width . 0.5))
                                           display-buffer-alist))
               (new-win (display-buffer target-buf)))
          
          (with-current-buffer target-buf
            (unless (derived-mode-p 'pdf-view-mode)
              (pdf-view-mode))
            (when (boundp 'display-line-numbers-mode)
              (display-line-numbers-mode -1)))
          
          (when new-win
            (with-selected-window new-win
              (my/pdf-view-fit-width-always))))))))

;; Uppercase M-O: Compile and Sync Engine (Targeted split)
(defun my/org-pdf-compile-and-sync ()
  "Force LaTeX compilation and display the fresh layout strictly targeted to the right split."
  (interactive)
  (when (and (eq major-mode 'org-mode) (buffer-file-name))
    (let* ((pdf-file (concat (file-name-sans-extension (buffer-file-name)) ".pdf")))
      
      ;; Run the compiler engine
      (org-latex-export-to-pdf)
      
      ;; Read the new file data 
      (let* ((pdf-buf (find-file-noselect pdf-file))
             (pdf-win (get-buffer-window pdf-buf)))
        
        (with-current-buffer pdf-buf
          (setq-local revert-without-query '(".pdf"))
          (unless (derived-mode-p 'pdf-view-mode)
            (pdf-view-mode))
          (when (boundp 'display-line-numbers-mode)
            (display-line-numbers-mode -1))
          ;; Reload the new page structures inside the buffer
          (pdf-view-revert-buffer nil t))
        
        ;; Open the side split if it isn't currently open
        (unless pdf-win
          ;; Dynamically apply the right-split rule ONLY to this exact file string
          (let ((display-buffer-alist (cons `(,(regexp-quote pdf-file)
                                               (display-buffer-in-side-window)
                                               (side . right)
                                               (slot . 0)
                                               (window-width . 0.5))
                                             display-buffer-alist)))
            (setq pdf-win (display-buffer pdf-buf))))
        
        ;; Force a clean margin redraw alignment
        (when pdf-win
          (with-selected-window pdf-win
            (my/pdf-view-fit-width-always)))))))

;; Bind Keyboards Actions to their specific functions across all Evil states
(with-eval-after-load 'evil-org
  (evil-define-key '(normal insert visual motion) org-mode-map
    (kbd "M-o") #'my/org-pdf-quick-toggle-window)
  (evil-define-key '(normal insert visual motion) org-mode-map
    (kbd "M-O") #'my/org-pdf-compile-and-sync))

(use-package vterm
  :defer t
  :commands (vterm
             vterm-other-window
             projectile-run-vterm
             projectile-run-vterm-other-window))

  (defun launch-xterm ()
    (interactive)
    (let ((buf (get-buffer "vscode-vterm-window")))
      (if (and buf (get-buffer-window buf))
          ;; If it's visible, hide it
          (delete-windows-on buf)
        ;; If it's hidden or doesn't exist, display it
        (let ((new-win (split-window-below)))
          (select-window new-win)
          (if buf
              (switch-to-buffer buf)
            (vterm "vscode-vterm-window"))))))

  (global-set-key (kbd "C-`") 'launch-xterm)
