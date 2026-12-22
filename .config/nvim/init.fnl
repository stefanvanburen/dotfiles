;;; Settings

;; Don't load netrw - using mini.files instead.
;; :h netrw-noload
(set vim.g.loaded_netrw 1)
(set vim.g.loaded_netrwPlugin 1)

;; Disable providers - unused.
(set vim.g.loaded_python3_provider 0)
(set vim.g.loaded_ruby_provider 0)
(set vim.g.loaded_node_provider 0)
(set vim.g.loaded_perl_provider 0)

;; LocalLeader is the comma key
(set vim.g.maplocalleader ",")

(let [opts {;; Start with all folds open.
            :foldlevelstart 99
            ;; Show text under fold with its highlighting
            :foldtext ""
            ;; on lines that will wrap, they instead 'break' and be visually indented by
            ;; the showbreak characters, drawn inside the indent. Wrapped list
            ;; items (per 'formatlistpat') indent to the item's text.
            ;; A string, as vim.opt only maps tables to key:value pairs for
            ;; a few options and silently empties this one.
            :breakindentopt "sbr,list:-1"
            :showbreak "↳ "
            ;; when using > and <, round the indent to a multiple of shiftwidth
            :shiftround true
            ;; Global substitutions by default.
            :gdefault true
            ;; Copy the indent of existing lines when autoindenting.
            :copyindent true
            ;; Invisible characters.
            :list true
            :listchars {:tab "⇥ " :eol "¬" :trail "⣿" :nbsp "␣"}
            ;; Override default grepprg to use default ripgrep settings
            :grepprg "rg --vimgrep"
            ;; always use the system clipboard for operations
            :clipboard :unnamedplus
            ;; turn off swapfiles - for now, I find these more of a headache than a benefit
            :swapfile false
            ;; persist undo history across sessions; matters more given swapfile is off
            :undofile true
            ;; Enable exrc to load .nvim.lua files.
            :exrc true
            ;; Highlight only the number column when using cursorline.
            :cursorlineopt :number
            :completeopt "fuzzy,menu,menuone,popup,noselect"
            ;; Convenience for automatic formatting.
            ;;   t - auto-wrap text using textwidth
            ;;   c - auto-wrap comments using textwidth, inserting the current comment leader automatically.
            ;;   q - allow formatting of comments with `gq`
            ;;   j - where it makes sense, remove a comment leader when joining lines
            ;;   r - auto-insert comment leading after <cr> in insert mode
            ;;   o - auto-insert comment leading after O in normal mode
            ;;   n - recognize numbered lists in text
            ;;   p - don't break lines at single spaces that follow periods
            ;;   1 - don't break a line after a one-letter word (break before it instead, if possible)
            ;;   l - long lines are not broken in insert mode
            :formatoptions :tcqjronp1l
            ;; Treat camelCase word parts as separate words
            :spelloptions :camel
            ;; Allow going past the end of the line in blockwise mode
            :virtualedit :block
            ;; Treat dash as `word` textobject part
            :iskeyword "@,48-57,_,192-255,-"
            ;; Show tab as this number of spaces
            :tabstop 2
            ;; Set the title of the window.
            :title true
            ;; Tied to CursorHold, which makes LSP document highlighting reasonable.
            :updatetime 250
            ;; ignore case when completing files / directories in wildmenu
            :wildignorecase true
            ;; Show partial off-screen results in a preview window.
            :inccommand :split
            ;; Use rounded borders for windows.
            :winborder :rounded}]
  (each [opt val (pairs opts)]
    (tset vim.opt opt val)))

;; linematch breaks :diffget and :diffput.
;; https://github.com/neovim/neovim/issues/22696
(vim.opt.diffopt:remove :linematch:40)

;;; Plugins

(set vim.g.diffs {:integrations {:fugitive true}
                  ;; Don't warn when hunks have too many lines to highlight.
                  :highlights {:warn_max_lines false}})

;; diffs-collection.nvim components: :Diff, :Review, and conflict handling.
(set vim.g.diffs_diff {})
(set vim.g.diffs_review {})
(set vim.g.diffs_conflict {})

(vim.api.nvim_create_autocmd :PackChanged
                             {:group (vim.api.nvim_create_augroup :pack-changed
                                                                  {})
                              :callback (fn [ev]
                                          (each [pkg cmd (pairs {:nvim-treesitter :TSUpdate
                                                                 :mason :MasonUpdate})]
                                            (when (and (= ev.data.spec.name pkg)
                                                       (= ev.data.kind :update))
                                              (when (not ev.data.active)
                                                (vim.cmd.packadd pkg))
                                              (vim.cmd {: cmd}))))})

(vim.pack.add ["https://github.com/nvim-mini/mini.nvim"
               ;; snippets
               "https://github.com/rafamadriz/friendly-snippets"
               "https://github.com/chrisgrieser/nvim-scissors"
               "https://github.com/chrisgrieser/nvim-origami"
               "https://github.com/tpope/vim-eunuch"
               "https://github.com/andymass/vim-matchup"
               "https://github.com/tpope/vim-abolish"
               "https://github.com/rktjmp/paperplanes.nvim"
               "https://github.com/tpope/vim-fugitive"
               "https://github.com/tpope/vim-rhubarb"
               "https://git.sr.ht/~willdurand/srht.vim"
               "https://git.sr.ht/~mellow/supplement.nvim"
               "https://github.com/barrettruth/diffs.nvim"
               "https://github.com/barrettruth/diffs-collection.nvim"
               "https://github.com/tpope/vim-dispatch"
               ;; dadbod's interactive :DB uses dispatch's :Start when present
               "https://github.com/tpope/vim-dadbod"
               "https://github.com/janet-lang/janet.vim"
               "https://github.com/qvalentin/helm-ls.nvim"
               "https://github.com/Olical/nfnl"
               "https://github.com/Olical/conjure"
               "https://github.com/gpanders/nvim-parinfer"
               "https://github.com/vim-test/vim-test"
               "https://github.com/neovim/nvim-lspconfig"
               "https://github.com/b0o/SchemaStore.nvim"
               "https://github.com/stevearc/conform.nvim"
               "https://github.com/mason-org/mason.nvim"
               "https://github.com/mason-org/mason-lspconfig.nvim"
               "https://github.com/nvim-treesitter/nvim-treesitter"
               "https://github.com/nvim-treesitter/nvim-treesitter-context"
               "https://github.com/julienvincent/nvim-paredit"
               ;; Colorschemes
               "https://github.com/stefanvanburen/rams"
               ;; lush is a dependency of zenbones
               "https://github.com/rktjmp/lush.nvim"
               "https://github.com/zenbones-theme/zenbones.nvim"
               "https://github.com/rose-pine/neovim"
               "https://github.com/stefanvanburen/usgc-nvim"
               "https://github.com/miikanissi/modus-themes.nvim"])

;; mini-basics should be first, to set up mappings like <Leader>
(let [mini-basics (require :mini.basics)]
  (mini-basics.setup {;; mappings override the default g0 and <C-S> from :h lsp-defaults
                      ;; for now, skip them.
                      ;; search: `*`/`#` don't move the cursor; `n`/`N` open
                      ;; only the folds they need.
                      :mappings {:basic false :search true}}))

;; <leader> mappings shouldn't be set up until now.
(local map vim.keymap.set)

;; mini modules that need nothing beyond the default setup.
(each [_ module (ipairs [:pairs
                         :splitjoin
                         ;; Alt+hjkl moves the current line, or the selection in Visual mode.
                         :move
                         :starter
                         ;; Enhanced `f`/`F`/`t`/`T`
                         :jump
                         :cmdline
                         ;; Use <CR> in normal mode to begin jumping.
                         :jump2d
                         :colors
                         :indentscope
                         :bracketed])]
  ((. (require (.. :mini. module)) :setup)))

;; mini.ai leaves `al` / `il` to Neovim's whole-buffer and current-line
;; textobjects, as its "last" variants go unused. :help MiniAi-default-al-il
(let [mini-ai (require :mini.ai)]
  (mini-ai.setup {:mappings {:around_last "" :inside_last ""}}))

;; mini.ai claims `an` / `in`, shadowing Neovim's treesitter parent/child
;; selection, so rebind that here.
(map :x "+" #(vim.treesitter.select :parent vim.v.count1)
     {:desc "Select parent node"})

(map :x "-" #(vim.treesitter.select :child vim.v.count1)
     {:desc "Select child node"})

(let [mini-keymap (require :mini.keymap)]
  (mini-keymap.setup)
  (mini-keymap.map_multistep :i :<CR> [:pmenu_accept :minipairs_cr])
  (mini-keymap.map_multistep :i :<BS> [:minipairs_bs]))

;; vim-matchup and vim-dispatch set no `desc` on their mappings, so the clue
;; window would show them blank. gen_clues.g and gen_clues.square_brackets
;; already describe the Normal-mode [%, ]%, and g%, leaving these.
(local matchup-clues
       ;; Wording matches the Normal-mode entries in gen_clues, so the same key
       ;; reads the same in both modes.
       [{:mode :x :keys "[%" :desc "Go to previous unmatched group"}
        {:mode :x :keys "]%" :desc "Go to next unmatched group"}
        {:mode :x :keys "g%" :desc "Cycle through matching groups"}
        {:mode :n :keys "z%" :desc "Go inside nearest block"}
        {:mode :x :keys "z%" :desc "Go inside nearest block"}])

;; `g'` and the identical `g`` alias, per :help dispatch.
(local dispatch-clues
       [{:mode :n :keys "g'<CR>" :desc ":Spawn"}
        {:mode :n :keys "g'<Space>" :desc ":Spawn (prompts for command)"}
        {:mode :n :keys "g'!" :desc ":Spawn!"}
        {:mode :n :keys "g'?" :desc "Show 'shell'"}
        {:mode :n :keys "g`<CR>" :desc ":Spawn"}
        {:mode :n :keys "g`<Space>" :desc ":Spawn (prompts for command)"}
        {:mode :n :keys "g`!" :desc ":Spawn!"}
        {:mode :n :keys "g`?" :desc "Show 'shell'"}])

;; Clue windows for the prefixes that have enough behind them to be worth
;; annotating. Individual mappings supply their own :desc, so the :clues here
;; only need to name the <Leader> groups (and only the pure prefixes — keys like
;; <Leader>m are mappings in their own right and keep their own description).
(let [mini-clue (require :mini.clue)]
  (mini-clue.setup {:triggers [{:mode :n :keys :<Leader>}
                               {:mode :x :keys :<Leader>}
                               {:mode :n :keys :<LocalLeader>}
                               {:mode :x :keys :<LocalLeader>}
                               {:mode :n :keys :g}
                               {:mode :x :keys :g}
                               {:mode :n :keys :z}
                               {:mode :x :keys :z}
                               {:mode :n :keys "'"}
                               {:mode :n :keys "`"}
                               {:mode :n :keys "\""}
                               {:mode :x :keys "\""}
                               {:mode :i :keys :<C-r>}
                               {:mode :c :keys :<C-r>}
                               {:mode :n :keys :<C-w>}
                               ;; mini.bracketed and mini.diff put a lot here.
                               {:mode :n :keys "["}
                               {:mode :n :keys "]"}]
                    :clues [(mini-clue.gen_clues.builtin_completion)
                            (mini-clue.gen_clues.g)
                            (mini-clue.gen_clues.marks)
                            (mini-clue.gen_clues.registers)
                            (mini-clue.gen_clues.square_brackets)
                            (mini-clue.gen_clues.windows)
                            (mini-clue.gen_clues.z)
                            {:mode :n :keys :<Leader>d :desc :+deps/db}
                            {:mode :n :keys :<Leader>e :desc "+edit config"}
                            {:mode :n :keys :<Leader>f :desc :+find}
                            {:mode :n :keys :<Leader>g :desc :+git}
                            {:mode :n :keys :<Leader>s :desc :+split/strip}
                            {:mode :n :keys :<Leader>t :desc :+test/tab}
                            {:mode :n :keys :<Leader>v :desc "+vertical split"}
                            matchup-clues
                            dispatch-clues]
                    ;; The window defaults to 30 columns and never wraps, which
                    ;; truncates the longer descriptions.
                    :window {:config {:width 50}}}))

(let [mini-trailspace (require :mini.trailspace)]
  (mini-trailspace.setup)
  (map :n :<leader>sw mini-trailspace.trim {:desc "Strip whitespace"}))

(let [mini-surround (require :mini.surround)]
  ;; vim-surround mappings - :help MiniSurround-vim-surround-config
  (mini-surround.setup {:mappings {:add :ys
                                   :delete :ds
                                   :find ""
                                   :find_left ""
                                   :highlight ""
                                   :replace :cs
                                   :update_n_lines ""
                                   :suffix_last ""
                                   :suffix_next ""}
                        :search_method :cover_or_next})
  (vim.keymap.del :x :ys)
  (map :x :S ":<C-U>lua MiniSurround.add('visual')<CR>"
       {:silent true :desc "Add surround (visual)"})
  (map :n :yss :ys_ {:remap true :desc "Surround current line"}))

(let [mini-pick (require :mini.pick)]
  (mini-pick.setup)
  (map :n :<leader>ff mini-pick.builtin.files {:desc "Pick files"})
  (map :n :<leader>fb mini-pick.builtin.buffers {:desc "Pick buffers"})
  (map :n :<leader>fl mini-pick.builtin.grep_live {:desc "Pick grep (live)"})
  (map :n :<leader>fh mini-pick.builtin.help {:desc "Pick help"})
  (map :n :<leader>fR mini-pick.builtin.resume {:desc "Resume last picker"}))

(let [mini-extra (require :mini.extra)]
  (map :n :<leader>fd mini-extra.pickers.diagnostic {:desc "Pick diagnostics"})
  (map :n :<leader>fg mini-extra.pickers.git_files {:desc "Pick git files"})
  (map :n :<leader>fm mini-extra.pickers.keymaps {:desc "Pick keymaps"})
  (map :n :<leader>fk mini-extra.pickers.manpages {:desc "Pick manpages"})
  (map :n :<leader>fo mini-extra.pickers.options {:desc "Pick options"})
  (map :n :<leader>fc mini-extra.pickers.colorschemes
       {:desc "Pick colorschemes"})
  (map :n :<leader>fr mini-extra.pickers.oldfiles {:desc "Pick recent files"})
  (map :n :<leader>fH mini-extra.pickers.git_hunks {:desc "Pick git hunks"})
  (map :n :<leader>ft mini-extra.pickers.treesitter
       {:desc "Pick treesitter nodes"})
  (map :n :<leader>f/ #(mini-extra.pickers.buf_lines {:scope :current})
       {:desc "Pick lines in buffer"})
  ;; `gO` lists document symbols but isn't fuzzy-searchable.
  (map :n :<leader>fs #(mini-extra.pickers.lsp {:scope :document_symbol})
       {:desc "Pick document symbols"})
  (map :n :<leader>fS #(mini-extra.pickers.lsp {:scope :workspace_symbol_live})
       {:desc "Pick workspace symbols (live)"})
  (map :n :<leader>fq #(mini-extra.pickers.list {:scope :quickfix})
       {:desc "Pick quickfix list"})
  (map :n :<leader>fj #(mini-extra.pickers.list {:scope :jump})
       {:desc "Pick jumplist"}))

(let [mini-misc (require :mini.misc)]
  (mini-misc.setup)
  ;; No `setup_termbg_sync`: it sets the terminal's background to Normal's
  ;; guibg via OSC 11, which is also how Nvim *asks* the terminal whether it
  ;; is light or dark. The query then just returns the color we set, so
  ;; 'background' never flips and an OS theme switch can't reach a running
  ;; instance. Matching the terminal's padding isn't worth losing that.
  (mini-misc.setup_restore_cursor)
  ;; Defaults to the nearest `.git` or `Makefile`, so cwd follows the repo (or
  ;; worktree — .git is a file there, which vim.fs.find still matches).
  (mini-misc.setup_auto_root)
  (map :n :<leader>z mini-misc.zoom {:desc "Toggle zoom of the current buffer"}))

;; References GitHub autolinks in commit messages: `#8`, `GH-8`, and
;; `owner/repo#8` for issues and pull requests; a SHA, `user@SHA`, and
;; `owner/repo@SHA` for commits.
;; https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/autolinked-references-and-urls
(local github-reference-patterns
       (let [sha "[%da-f][%da-f][%da-f][%da-f][%da-f][%da-f][%da-f]+"
             owner "%f[%w_.%-/][%w%-]+"
             repo "/[%w_.%-]+"
             word-end "%f[^%w_]"]
         (icollect [_ pattern (ipairs ["%f[#%w_]#%d+"
                                       "%f[%w_]GH%-%d+"
                                       (.. owner repo "#%d+")
                                       (.. "%f[%w_@]" sha)
                                       (.. owner "@" sha)
                                       (.. owner repo "@" sha)])]
           #(when (= (. vim.bo $1 :filetype) :gitcommit)
              (.. pattern word-end)))))

(local github-reference-nodes
       {:subject true :message_line true :trailer true :breaking_change true})

;; Skips references outside the commit message (comments, the verbose diff)
;; and SHA matches that are all digits or longer than a full SHA.
(fn github-reference-group [buf text data]
  (let [sha (or (text:match "@(%x+)$") (text:match "^%x+$"))
        plausible-sha? (or (= nil sha)
                           (and (<= (length sha) 40) (sha:find "%a")))]
    (var node
         (vim.treesitter.get_node {:bufnr buf
                                   :pos [(- data.line 1) (- data.from_col 1)]}))
    (while (and node (not (. github-reference-nodes (node:type))))
      (set node (node:parent)))
    (when (and node plausible-sha?)
      "@markup.link")))

;; The `owner/repo` of the GitHub `origin` remote for the repository `buf`
;; lives in, cached in `b:github_repo` (`false` when there isn't one).
(fn github-repo [buf]
  (when (= nil (. vim.b buf :github_repo))
    (let [dir (vim.fs.dirname (vim.api.nvim_buf_get_name buf))
          result (: (vim.system [:git :-C dir :remote :get-url :origin]
                                {:text true}) :wait)
          remote (if (= result.code 0) (vim.trim result.stdout) "")]
      (set (. vim.b buf :github_repo)
           (or (: (remote:gsub "%.git$" "") :match
                  "github%.com[:/]([^/]+/[^/]+)$") false))))
  (or (. vim.b buf :github_repo) nil))

;; The github.com path a reference matched by
;; `github-reference-patterns` points to, resolving references without an
;; `owner/repo` against `here`.
(fn github-reference-path [text here]
  (let [(repo issue) (text:match "^(.+/.+)#(%d+)$")
        local-issue (or (text:match "^#(%d+)$") (text:match "^GH%-(%d+)$"))
        (repo-commit repo-sha) (text:match "^(.+/.+)@(%x+)$")
        (user user-sha) (text:match "^([^/]+)@(%x+)$")
        sha (text:match "^%x+$")]
    (if repo (.. repo :/issues/ issue)
        (and local-issue here) (.. here :/issues/ local-issue)
        repo-commit (.. repo-commit :/commit/ repo-sha)
        (and user here) (.. user "/" (here:match "[^/]+$") :/commit/ user-sha)
        (and sha here) (.. here :/commit/ sha))))

;; Attaches the reference's URL to its highlight, which |gx| opens.
(fn github-reference-extmark [buf text data]
  (let [path (github-reference-path text (github-repo buf))]
    {:hl_group data.hl_group
     :end_row (- data.line 1)
     :end_col data.to_col
     :priority 200
     :url (when path (.. "https://github.com/" path))}))

(let [mini-hipatterns (require :mini.hipatterns)]
  (mini-hipatterns.setup {:highlighters {:github_reference {:pattern github-reference-patterns
                                                            :group github-reference-group
                                                            :extmark_opts github-reference-extmark}
                                         :hex_color (mini-hipatterns.gen_highlighter.hex_color)
                                         :fixme {:pattern :FIXME
                                                 :group :MiniHipatternsFixme}
                                         :hack {:pattern :HACK
                                                :group :MiniHipatternsHack}
                                         :todo {:pattern :TODO
                                                :group :MiniHipatternsTodo}
                                         :note {:pattern :NOTE
                                                :group :MiniHipatternsNote}}}))

;; Scope lines are noise in buffers that aren't source code, and upstream
;; deliberately leaves the choice of where to disable to the user.
(vim.api.nvim_create_autocmd :FileType
                             {:group (vim.api.nvim_create_augroup :indentscope-disable
                                                                  {})
                              :pattern [:checkhealth
                                        :diff
                                        :fugitive
                                        :git
                                        :gitcommit
                                        :help
                                        :man
                                        :minifiles
                                        :qf
                                        :starter]
                              :callback (fn [args]
                                          (tset (. vim.b args.buf)
                                                :miniindentscope_disable true))})

(let [mini-files (require :mini.files)]
  (mini-files.setup {:mappings {:go_in_plus :<CR>}})
  (map :n "-" #(let [buf-name (vim.api.nvim_buf_get_name 0)]
                 (if (vim.uv.fs_stat buf-name)
                     (mini-files.open buf-name false)
                     (mini-files.open)))
       {:desc "Open the file picker from the current file, or in the current working directory if the file does not exist"}))

(let [mini-notify (require :mini.notify)]
  (mini-notify.setup)
  (map :n :<leader>fn mini-notify.show_history {:desc "Pick notifications"}))

(let [mini-diff (require :mini.diff)]
  (mini-diff.setup {:view {:signs {:add "┃" :change "┃" :delete "▁"}
                           :style :sign}})
  ;; gh/gH/]h/[h/]H/[H come from the default mappings; the overlay doesn't.
  (map :n :<leader>go mini-diff.toggle_overlay {:desc "Toggle diff overlay"}))

(let [mini-git (require :mini.git)]
  (mini-git.setup)
  ;; Dispatches on context: a commit hash under the cursor shows that commit, a
  ;; line in diff output shows its source, and anything else shows the range
  ;; history — which is what makes the Visual-mode mapping worthwhile.
  (map [:n :x] :<leader>gi mini-git.show_at_cursor {:desc "Git info at cursor"}))

(let [mini-icons (require :mini.icons)]
  (mini-icons.setup {:style :ascii})
  ;; Prepends an icon to every LSP completion kind. Loads all of vim.lsp, which
  ;; the LSP config below pulls in regardless.
  (mini-icons.tweak_lsp_kind))

(each [_ module (ipairs [;; Initialize below mini-git and mini-diff for integration.
                         :statusline
                         ;; Initialize below mini-icons, whose :ascii style it uses
                         ;; for the buffer icons. Sets 'showtabline' to 2 itself.
                         :tabline
                         :input
                         :statuscolumn])]
  ((. (require (.. :mini. module)) :setup)))

;;;; snippets

(local snippets-dir (vim.fs.joinpath (vim.fn.stdpath :config) :snippets))

(let [mini-snippets (require :mini.snippets)]
  (mini-snippets.setup {:snippets [(mini-snippets.gen_loader.from_file (vim.fs.joinpath snippets-dir
                                                                                        :global.json))
                                   ;; pull in snippets matching language types, from friendly-snippets
                                   (mini-snippets.gen_loader.from_lang)]}))

(let [scissors (require :scissors)]
  (scissors.setup {:snippetDir snippets-dir}))

;;;;

(let [origami (require :origami)]
  (origami.setup {;; drop comments from autofold kinds, which are important.
                  :autoFold {:kinds [:imports]}
                  ;; Disable keymaps
                  :foldKeymaps {:setup false}}))

(set vim.g.matchup_matchparen_offscreen {:method :popup})
(let [paperplanes (require :paperplanes)]
  (paperplanes.setup {:provider :gist}))

;; Remove legacy fugitive commands (which only result in warnings, rather than something useful)
(set vim.g.fugitive_legacy_commands 0)

;; vim-dispatch
(map :n :<leader>mm ":make<cr>" {:desc ":make"})
(map :n :<leader>MM ":Make<cr>" {:desc ":Make (vim-dispatch async)"})
(map :n :<leader>m! ":make!<cr>" {:desc ":make! (no jump to first error)"})
(map :n :<leader>M! ":Make!<cr>"
     {:desc ":Make! (vim-dispatch async, no jump to first error)"})

;; Set DATABASE_URL in the environment to access the configured database via dadbod.
(map :n :<leader>db #(vim.cmd {:cmd :DB :args [:$DATABASE_URL]})
     {:desc "Open dadbod to the current $DATABASE_URL"})

;; Filetype-specific plugins

;; NOTE: sql in conjure defaults to postgres.
;; for sqlite (using `sqlite3` CLI):
;; (set vim.g.conjure#client#sql#stdio#command "sqlite3 <.db-file-path>")
;; (set vim.g.conjure#client#sql#stdio#prompt_pattern "sqlite> ")
(set vim.g.conjure#highlight#enabled true)
(set vim.g.conjure#client#clojure#nrepl#connection#auto_repl#hidden true)
(set vim.g.conjure#filetype#janet :conjure.client.janet.stdio)
(set vim.g.conjure#mapping#doc_word false)

(set vim.g.test#strategy :neovim_sticky)
;; reopen the buffer if it's already open
(set vim.g.test#neovim_sticky#reopen_window 1)
;; use a little less vertical space; 30% instead of 50% is good.
;; horizontal is easier to view than vertical.
(set vim.g.test#neovim#term_position "horizontal 30")
(map :n :<leader>tt #(vim.cmd {:cmd :TestNearest}) {:desc "Run nearest test"})
(map :n :<leader>tf #(vim.cmd {:cmd :TestFile})
     {:desc "Run all tests in the file"})

(let [conform (require :conform)]
  ;; https://github.com/stevearc/conform.nvim?tab=readme-ov-file#formatters
  (conform.setup {:formatters_by_ft {:fennel [:fnlfmt]
                                     :fish [:fish_indent]
                                     :yaml {:lsp_format :never}
                                     :json5 {:lsp_format :never}}
                  :format_on_save {:timeout_ms 5000}
                  :default_format_opts {:lsp_format :fallback}})
  (set vim.o.formatexpr conform.formatexpr))

(let [mason (require :mason)]
  (mason.setup))

(let [mason-lspconfig (require :mason-lspconfig)]
  ;; Disable auto-enable; servers are enabled explicitly below via vim.lsp.enable.
  ;; ensure_installed lists the enabled servers that Mason installs; the rest
  ;; come from the Brewfile or a project's toolchain.
  (mason-lspconfig.setup {:automatic_enable false
                          :ensure_installed [:bashls
                                             :clojure_lsp
                                             :csskit
                                             :docker_language_server
                                             :fennel_ls
                                             :gh_actions_ls
                                             :golangci_lint_ls
                                             :gopls
                                             :jsonls
                                             :just
                                             :lua_ls
                                             :postgres_lsp
                                             :shuck
                                             :ts_query_ls
                                             :tsc
                                             :yamlls]}))

;; Install info for one of my parser forks, tracking the head of `branch`.
;; nvim-treesitter only reinstalls a parser when its revision changes, so the
;; revision is the branch's current commit. Looking it up needs the network,
;; and the `TSUpdate` event also fires during startup, so the lookup waits
;; until Neovim has started; before that the revision is left out, which still
;; installs a missing parser from the branch.
(fn parser-fork [url branch]
  (let [head (when (= vim.v.vim_did_enter 1)
               (let [result (: (vim.system [:git
                                            :ls-remote
                                            url
                                            (.. :refs/heads/ branch)]
                                           {:text true :timeout 10000})
                               :wait)]
                 (when (= result.code 0)
                   (result.stdout:match "^%x+"))))]
    {: url : branch :revision head}))

;; My fork of tree-sitter-go parses Go 1.26 `new(expr)`, Go 1.27 generic
;; methods, Go 1.28 composite literals with inferred types, and shadowed
;; `make`/`new`, all of which upstream misparses.
(vim.api.nvim_create_autocmd :User
                             {:group (vim.api.nvim_create_augroup :treesitter-go-fork
                                                                  {})
                              :pattern :TSUpdate
                              :callback #(tset (require :nvim-treesitter.parsers)
                                               :go :install_info
                                               (parser-fork "https://github.com/stefanvanburen/tree-sitter-go"
                                                            :master))})

;; nvim-treesitter doesn't ship CEL, so register my fork of tree-sitter-cel,
;; which parses the optional syntax and backtick-escaped field names. Its
;; queries are written for the tree-sitter CLI, where the first matching
;; pattern wins, so the Neovim versions live in queries/cel/ instead.
(vim.api.nvim_create_autocmd :User
                             {:group (vim.api.nvim_create_augroup :treesitter-cel-fork
                                                                  {})
                              :pattern :TSUpdate
                              :callback #(tset (require :nvim-treesitter.parsers)
                                               :cel
                                               {:install_info (parser-fork "https://github.com/stefanvanburen/tree-sitter-cel"
                                                                           :main)})})

;; nvim-treesitter's mermaid parser fails on much of Mermaid's syntax. My fork
;; of pappasam's rewrite covers it, and its nodes are named differently, so its
;; own queries come along.
(vim.api.nvim_create_autocmd :User
                             {:group (vim.api.nvim_create_augroup :treesitter-mermaid-fork
                                                                  {})
                              :pattern :TSUpdate
                              :callback #(tset (require :nvim-treesitter.parsers)
                                               :mermaid :install_info
                                               (doto (parser-fork "https://github.com/stefanvanburen/tree-sitter-mermaid"
                                                                  :main)
                                                 (tset :queries :queries)))})

(let [treesitter (require :nvim-treesitter) ;; Parsers to install.
      treesitter-parsers [:c
                          :lua
                          :vim
                          :vimdoc
                          :query
                          :bash
                          :c_sharp
                          :cel
                          :clojure
                          :comment
                          :css
                          :csv
                          :djot
                          :dockerfile
                          :editorconfig
                          :fennel
                          :fish
                          :git_config
                          :git_rebase
                          :gitattributes
                          :gitcommit
                          :gitignore
                          :go
                          :gomod
                          :gosum
                          :gotmpl
                          :helm
                          :html
                          :http
                          :janet_simple
                          :java
                          :javascript
                          :json
                          :json5
                          :jsx
                          :just
                          :kotlin
                          :make
                          :markdown
                          :markdown_inline
                          :mermaid
                          :proto
                          :python
                          :requirements
                          :ruby
                          :rust
                          :sql
                          :ssh_config
                          :starlark
                          :textproto
                          :toml
                          :tsv
                          :tsx
                          :typescript
                          :vhs
                          :xml
                          :yaml
                          :zig]]
  (treesitter.install treesitter-parsers)
  ;; No :pattern — a FileType pattern matches the filetype string exactly, and
  ;; filetype names often differ from parser names (cs/c_sharp, sh/bash,
  ;; typescriptreact/tsx). `start` failing is the test for "no parser".
  (vim.api.nvim_create_autocmd :FileType
                               {:group (vim.api.nvim_create_augroup :treesitter
                                                                    {})
                                :callback (fn [args]
                                            (when (pcall vim.treesitter.start
                                                         args.buf)
                                              ;; Default to treesitter folding (overridden if LSP supports it).
                                              ;; [0] scopes these window options to the buffer.
                                              (tset vim.wo 0 0 :foldexpr
                                                    vim.treesitter.foldexpr)
                                              (tset vim.wo 0 0 :foldmethod
                                                    :expr)))}))

(let [filetype-to-langs {:c_sharp [:csharp]
                         :bash [:shellsession :console :shell_session]
                         ;; Markdown fences tagged "patch".
                         :diff [:patch]
                         :objc [:objectivec]
                         :proto [:protobuf]
                         :yaml [:buf-config :yaml.github-actions]
                         ;; Tiltfiles use Starlark syntax, so the "tiltfile"
                         ;; filetype should be highlighted with the "starlark"
                         ;; parser (register's args are (lang, filetype), not
                         ;; the other way around).
                         :starlark [:tiltfile]}]
  (each [filetype langs (pairs filetype-to-langs)]
    (vim.treesitter.language.register filetype langs)))

;; NOTE: This must be after adding treesitter.
(let [nvim-paredit (require :nvim-paredit)]
  (nvim-paredit.setup))

;; Non-lazy plugin loaders must call setup() explicitly; without it only the
;; ftdetect/ftplugin runtime files load (filetype detection + matchparen), and
;; the conceal/indent-hint/action-highlight features stay off. Needs the helm
;; treesitter parser, hence after treesitter.
(let [helm-ls (require :helm-ls)]
  (helm-ls.setup))

;; https://smallseasons.guide
;; https://stefan.vanburen.xyz/blog/small-seasons/
(fn seasonal-colorscheme []
  (let [now (os.date :*t)]
    (case now.month
      1 :miniwinter
      2 (if (< now.day 4) :miniwinter :minispring)
      3 :minispring
      4 :minispring
      5 (if (< now.day 6) :minispring :minisummer)
      6 :minisummer
      7 :minisummer
      8 (if (< now.day 8) :minisummer :miniautumn)
      9 :miniautumn
      10 :miniautumn
      11 (if (< now.day 8) :miniautumn :miniwinter)
      12 :miniwinter)))

;; Semantic-token highlights that colorschemes leave out or get wrong for
;; constants. Each is scoped to one language because the same token means
;; different things per server: TypeScript servers mark every `const`
;; binding readonly, whether or not its value is constant.
(local semantic-highlights
       {;; https://go.dev/gopls/editor/vim#semantic-tokens-shadowing
        "@lsp.mod.shadowing.go" {:bold true :underline true}
        ;; gopls marks constants readonly. mini.hues leaves the modifier
        ;; unlinked, so the variable color covers tree-sitter's @constant.
        "@lsp.mod.readonly.go" {:link "@constant"}
        ;; `iota` is readonly too; this more specific group keeps it a builtin.
        "@lsp.typemod.variable.defaultLibrary.go" {:link "@constant.builtin"}
        ;; gopls marks package-level `var`s static, which modus links to
        ;; @constant. Cleared, tree-sitter's @variable shows through.
        "@lsp.typemod.variable.static.go" {}
        ;; ty marks ALL_CAPS names readonly, matching tree-sitter's @constant.
        "@lsp.mod.readonly.python" {:link "@constant"}})

(vim.api.nvim_create_autocmd :ColorScheme
                             {:group (vim.api.nvim_create_augroup :lsp-semantic-highlights
                                                                  {})
                              :callback #(each [group hl (pairs semantic-highlights)]
                                           (vim.api.nvim_set_hl 0 group hl))})

;; mini.hues links LspReferenceWrite to LspReferenceText, and modus gives the
;; two the same colors, as both do LspReferenceRead, so a write looks the same
;; as a read. Underlining it on the same background tells them apart.
(vim.api.nvim_create_autocmd :ColorScheme
                             {:group (vim.api.nvim_create_augroup :lsp-reference-write
                                                                  {})
                              :callback #(vim.api.nvim_set_hl 0
                                                              :LspReferenceWrite
                                                              (doto (vim.api.nvim_get_hl 0
                                                                                         {:name :LspReferenceText
                                                                                          :link false})
                                                                (tset :underline
                                                                      true)))})

(vim.cmd.colorscheme (seasonal-colorscheme))

;; The mini.hues colorschemes read 'background' once, when their colors file is
;; sourced, so they don't follow a later flip on their own. Nvim does update
;; 'background' by itself when the terminal sends a theme update notification
;; (DEC mode 2031), so re-sourcing on that change is what makes an OS
;; light/dark switch reach an already-running instance.
;; `nested` matters: without it the re-source clears every highlight group
;; without firing ColorScheme, so anything deriving colors on that event
;; (diffs.nvim, for one) never re-runs and is left cleared.
(vim.api.nvim_create_autocmd :OptionSet
                             {:group (vim.api.nvim_create_augroup :background
                                                                  {})
                              :nested true
                              :pattern :background
                              :callback #(vim.cmd.colorscheme (seasonal-colorscheme))})

;;; Autocommands and FileType settings

(vim.api.nvim_create_autocmd :VimResized
                             {:group (vim.api.nvim_create_augroup :resize {})
                              :command ":wincmd ="})

;; Inlined replacement for lewis6991/fileline.nvim. Jumps to the right line
;; (and column) when a file is opened with a trailing location spec, e.g.
;; `nvim foo.go:42:7`. Adds GitHub `#Lnnn` fragments on top of upstream's
;; colon/paren formats.
(local fileline-patterns
       ;; More-specific first so e.g. "foo:10:5" isn't truncated by the
       ;; line-only pattern. The non-capturing tail in the GitHub range
       ;; pattern lets it slot into the shared (file line col) destructure;
       ;; ranges land on the start line, same as a plain `#Lnnn` jump.
       ["^(.+):(%d+):(%d+):?$"
        "^(.+):(%d+):?$"
        "^(.+)%((%d+):(%d+)%)$"
        "^(.+)%((%d+)%)$"
        "^(.+)#L(%d+)-L?%d+$"
        "^(.+)#L(%d+)$"])

(fn parse-fileline [name]
  (var result nil)
  (each [_ pat (ipairs fileline-patterns) &until result]
    (let [(file line col) (string.match name pat)]
      (when file
        (set result {: file :line (tonumber line) :col (tonumber col)}))))
  result)

(fn fileline-jump [args]
  (let [parsed (when (= (. vim.bo args.buf :buftype) "")
                 (parse-fileline args.file))]
    (when (and parsed (= 1 (vim.fn.filereadable parsed.file)))
      (let [orphan args.buf]
        (vim.cmd.edit {:args [(vim.fn.fnameescape parsed.file)]
                       :mods {:keepalt true}})
        (vim.schedule #(when (vim.api.nvim_buf_is_valid orphan)
                         (vim.api.nvim_buf_delete orphan {})))
        (let [lnum (math.max 1
                             (math.min parsed.line
                                       (vim.api.nvim_buf_line_count 0)))
              ccol (if parsed.col (math.max 0 (- parsed.col 1)) 0)]
          (vim.api.nvim_win_set_cursor 0 [lnum ccol]))
        (vim.cmd.normal {:args [:zvzz] :bang true})))))

(vim.api.nvim_create_autocmd :BufNewFile
                             {:group (vim.api.nvim_create_augroup :fileline {})
                              :nested true
                              :callback fileline-jump})

(local two-space {:expandtab true :shiftwidth 2})
(local four-space {:expandtab true :shiftwidth 4})
(local go-template {:expandtab true
                    :shiftwidth 2
                    :commentstring "{{/* %s */}}"})

(local four-space-hash {:expandtab true :shiftwidth 4 :commentstring "# %s"})

(local git-folds
       {:foldmethod :expr :foldexpr (. (require :mini.git) :diff_foldexpr)})

(local filetype-settings
       {:go {:expandtab false :textwidth 100}
        :javascript two-space
        :javascriptreact two-space
        :typescript two-space
        :typescriptreact two-space
        :html two-space
        :css two-space
        ;; C#
        :cs {:commentstring "// %s"}
        :helm go-template
        :gotmpl go-template
        :fish four-space-hash
        :yaml two-space
        :buf-config two-space
        :svg two-space
        :json two-space
        :json5 two-space
        :bash two-space
        :toml two-space
        :python four-space
        :xml four-space
        :starlark four-space-hash
        :proto {:expandtab true
                :shiftwidth 2
                :commentstring "// %s"
                :cindent true}
        :gitcommit {:spell true}
        :gitconfig {:expandtab false :shiftwidth 2}
        ;; Fold mini.git and plain diff output by file entry and hunk. This
        ;; autocmd is registered after the treesitter one, so it wins for these
        ;; two filetypes.
        :git git-folds
        :diff git-folds
        :fennel {:commentstring ";; %s"}
        :sql {:wrap true :commentstring "-- %s" :expandtab true :shiftwidth 4}
        :clojure {:expandtab true :textwidth 80}
        :kotlin {:commentstring "// %s"}
        :just {:expandtab true :shiftwidth 4}
        :markdown {:spell true :wrap true :expandtab false}
        ;; The default 'indentkeys', and `end`.
        :mermaid {:indentexpr "v:lua.require'nvim-treesitter'.indentexpr()"
                  :indentkeys "0{,0},0),0],:,0#,!^F,o,O,e,0=end"}})

(vim.api.nvim_create_autocmd :FileType
                             {:group (vim.api.nvim_create_augroup :filetypes {})
                              ;; A FileType autocmd pattern only matches the filetype string
                              ;; exactly, so compound filetypes like "yaml.github-actions" (set
                              ;; via vim.filetype.add below) must be listed explicitly here, in
                              ;; addition to their leading "yaml" component.
                              :pattern (doto (vim.tbl_keys filetype-settings)
                                         (table.insert :yaml.github-actions))
                              :callback (fn [args]
                                          ;; args.match is the actual filetype, which for compound
                                          ;; filetypes like "yaml.github-actions" won't be a literal
                                          ;; key; fall back to the leading component.
                                          (let [ft args.match
                                                settings (or (. filetype-settings
                                                                ft)
                                                             (. filetype-settings
                                                                (string.match ft
                                                                              "^([^.]+)")))]
                                            (when settings
                                              (each [name value (pairs settings)]
                                                (vim.api.nvim_set_option_value name
                                                                               value
                                                                               {:scope :local})))))})

;; Draw mermaid blocks with termaid. The diagram hangs below the closing fence
;; because virtual lines anchored to a concealed line are hidden too.
(let [ns (vim.api.nvim_create_namespace :mermaid)
      query (vim.treesitter.query.parse :markdown
                                        "((fenced_code_block (info_string (language) @lang) (code_fence_content) @body) (#eq? @lang \"mermaid\"))")]
  (fn render [buf]
    (vim.api.nvim_buf_clear_namespace buf ns 0 -1)
    (let [root (: (. (: (vim.treesitter.get_parser buf :markdown) :parse) 1)
                  :root)
          width (tostring (- (vim.api.nvim_win_get_width 0) 8))
          ;; Start every diagram before waiting for any, as each takes a while.
          diagrams (icollect [id node (query:iter_captures root buf)]
                     (when (= (. query.captures id) :body)
                       {: node
                        :process (vim.system [:termaid :--width width]
                                             {:stdin (vim.treesitter.get_node_text node
                                                                                   buf)
                                              :text true})}))]
      (each [_ {: node : process} (ipairs diagrams)]
        (let [(first _ last _) (node:range)
              result (process:wait)]
          (when (= result.code 0)
            (vim.api.nvim_buf_set_extmark buf ns first 0
                                          {:end_row (- last 1)
                                           :conceal_lines ""})
            (vim.api.nvim_buf_set_extmark buf ns (+ last 1) 0
                                          {:strict false
                                           :virt_lines_above true
                                           :virt_lines (icollect [_ line (ipairs (vim.split result.stdout
                                                                                            "\n"
                                                                                            {:trimempty true}))]
                                                         [[line :Normal]])}))))))

  (fn refresh [buf]
    (when (and (= (. vim.bo buf :filetype) :markdown)
               (= 1 (vim.fn.executable :termaid)))
      (render buf)))

  (let [group (vim.api.nvim_create_augroup :mermaid {})]
    (vim.api.nvim_create_autocmd [:BufWinEnter :InsertLeave :TextChanged]
                                 {: group
                                  :callback (fn [{: buf}] (refresh buf))})
    (vim.api.nvim_create_autocmd :WinResized
                                 {: group
                                  :callback #(each [_ win (ipairs vim.v.event.windows)]
                                               (vim.api.nvim_win_call win
                                                                      #(refresh (vim.api.nvim_win_get_buf win))))})))

;; nvim's markdown ftplugin sources ftplugin/html.vim, which adds `<:>` to
;; 'matchpairs' and b:match_words. vim-matchup then treats the `>` and `<`
;; starting each line of an HTTP transcript as a bracket and searches up to
;; 400 lines for its partner on every cursor move. HTML tags still match
;; through the remaining b:match_words entries. vim-matchup builds its
;; delimiter lists on its own (earlier) FileType autocmd, so rebuild them.
(vim.api.nvim_create_autocmd :FileType
                             {:group (vim.api.nvim_create_augroup :markdown-angle-brackets
                                                                  {})
                              :pattern :markdown
                              :callback (fn []
                                          (vim.opt_local.matchpairs:remove "<:>")
                                          (when vim.b.match_words
                                            (set vim.b.match_words
                                                 (pick-values 1
                                                              (string.gsub vim.b.match_words
                                                                           "<:>,"
                                                                           "" 1))))
                                          (when (= 1
                                                   (vim.fn.exists "*matchup#loader#init_buffer"))
                                            ((. vim.fn
                                                "matchup#loader#init_buffer"))))})

(vim.filetype.add {:extension {:mdx :markdown
                               :star :starlark
                               :gotext :gotmpl
                               :gotmpl :gotmpl
                               :theme :fish
                               :code-workspace :jsonc
                               ;; nvim's default *.sh detector always returns
                               ;; filetype=sh and only sets b:is_bash from the
                               ;; shebang. That blocks bashls (filetype=bash)
                               ;; from attaching. Promote to bash when the
                               ;; shebang is bash; otherwise return nil so
                               ;; default detection (incl. b:is_sh) still runs.
                               :sh (fn [_path bufnr]
                                     (let [first-line (. (vim.api.nvim_buf_get_lines bufnr
                                                                                     0
                                                                                     1
                                                                                     false)
                                                         1)]
                                       (when (and first-line
                                                  ;; %f matches a frontier, anchoring
                                                  ;; "bash" as a whole word.
                                                  (string.match first-line
                                                                "^#!.*%f[%w]bash%f[%W]"))
                                         :bash)))}
                   :filename {:.ignore :gitignore
                              :.dockerignore :gitignore
                              :buf.yaml :buf-config
                              :buf.gen.yaml :buf-config
                              :buf.policy.yaml :buf-config
                              :buf.lock :buf-config
                              :uv.lock :toml
                              :Tiltfile :tiltfile
                              :.envrc :bash
                              :.envrc.local :bash
                              :.helmignore :gitignore
                              :Chart.lock :yaml
                              :.psqlrc :sql
                              ;; flox
                              :manifest.lock :json}
                   :pattern {".*/%.github/workflows/.*%.ya?ml" :yaml.github-actions
                             ;; Go text/template sources for generated Go.
                             ".*%.go%.tpl" :gotmpl
                             ".*%.go%.tmpl" :gotmpl
                             ;; Helm-templated yaml outside templates/. Scoped
                             ;; to charts because Terraform also uses *.yaml.tpl.
                             ".*/charts/.*%.ya?ml%.tpl" :helm
                             ".*/git/message" :gitcommit
                             ".*/newsboat/config" :conf}})

;; Names the language a gotmpl buffer's text renders to, from its file
;; extension, for after/queries/gotmpl/injections.scm: a Hugo layout ending in
;; .html gets HTML between its actions. Other extensions get no injection.
(let [host-langs {:html :html :xml :xml :svg :xml}]
  (vim.treesitter.query.add_directive :set-gotmpl-host-lang!
                                      (fn [_ _ source _ metadata]
                                        (when (= (type source) :number)
                                          (let [name (vim.api.nvim_buf_get_name source)]
                                            (tset metadata :injection.language
                                                  (. host-langs
                                                     (or (name:match "%.(%w+)$")
                                                         ""))))))
                                      {:force true}))

;; Template files.
(let [template-dir (vim.fs.joinpath (vim.fn.stdpath :config) :templates)]
  (vim.api.nvim_create_autocmd :BufNewFile
                               {:group (vim.api.nvim_create_augroup :templates
                                                                    {})
                                :pattern "*"
                                :callback (fn [args]
                                            (let [fname (vim.fs.basename args.file)
                                                  ext (vim.fn.fnamemodify args.file
                                                                          ":e")
                                                  ft (. vim.bo args.buf
                                                        :filetype)]
                                              (var done? false)
                                              (each [_ candidate (ipairs [fname
                                                                          ext
                                                                          ft])
                                                     &until done?]
                                                (when (not= candidate "")
                                                  (let [tmpl (vim.fs.joinpath template-dir
                                                                              (: "%s.tmpl"
                                                                                 :format
                                                                                 candidate))
                                                        f (io.open tmpl :r)]
                                                    (when f
                                                      (let [content (f:read :*a)]
                                                        (f:close)
                                                        (vim.snippet.expand content)
                                                        (set done? true))))))))}))

;;; Mappings

(map :n :<leader>du vim.pack.update {:desc "Update plugins"})
(map :n :<leader>ma #(vim.cmd {:cmd :Mason}) {:desc ":Mason"})
(map :n :<leader>ch #(vim.cmd {:cmd :checkhealth}) {:desc ":checkhealth"})

;; ; -> :
(map :n ";" ":" {:desc "Enter command mode"})

;; Fugitive
(map :n :<leader>gs #(vim.cmd {:cmd :Git :mods {:vertical true}})
     {:desc "Open :Git in a vertical split"})

(map :n :<leader>gw #(vim.cmd {:cmd :Gwrite}) {:desc ":Gwrite"})
(map :n :<leader>gc #(vim.cmd {:cmd :Git :args [:commit]})
     {:desc ":Git commit"})

(map :n :<leader>gp #(vim.cmd {:cmd :Git :args [:push]}) {:desc ":Git push"})
(map :n :<leader>gb #(vim.cmd {:cmd :Git :args [:blame]}) {:desc ":Git blame"})

;; move by visual lines instead of real lines, except when a count is provided,
;; which helps when targeting a specific line with `relativenumber`.
(map [:n :v] :j #(if (not= vim.v.count 0) :j :gj)
     {:expr true :desc "Down by visual line (gj when no count)"})

(map [:n :v] :k #(if (not= vim.v.count 0) :k :gk)
     {:expr true :desc "Up by visual line (gk when no count)"})

;; Navigate between matching brackets
;; These specifically `remap` because we want to be bound to whatever % is
;; (currently vim-matchup).
(map [:n :v] :<tab> "%"
     {:remap true :desc "Navigate between matching brackets"})

;; edit config files
(each [keymap file (pairs {:<leader>ef :$HOME/.config/fish/config.fish
                           :<leader>egi :$HOME/.config/git/config
                           :<leader>ev :$HOME/.config/nvim/init.fnl})]
  (map :n keymap #(vim.cmd {:cmd :edit :args [file]})
       {:desc (.. ":edit " file)}))

(map :n :<leader>w #(vim.cmd {:cmd :write})
     {:desc ":write the buffer to the file"})

(map :n :<leader>ss #(vim.cmd {:cmd :split})
     {:desc "Create a horizontal split"})

(map :n :<leader>vs #(vim.cmd {:cmd :vsplit}) {:desc "Create a vertical split"})

;; Swap the behavior of the ^ and 0 operators
;; ^ Usually goes to the first non-whitespace character, while 0 goes to the
;; first column in the line. ^ is more useful, but harder to hit, so swap it
;; with 0
(map :n :0 "^" {:desc "Go to first non-whitespace character"})
(map :n "^" :0 {:desc "Go to first column in the line"})

(map :n :<C-d> :<C-d>zz {:desc "Half-page down, recentered"})
(map :n :<C-f> :<C-f>zz {:desc "Page down, recentered"})
(map :n :<C-b> :<C-b>zz {:desc "Page up, recentered"})
(map :n :<C-u> :<C-u>zz {:desc "Half-page up, recentered"})

(map :n :c "\"_c" {:desc "Change to black-hole register"})
(map :n :C "\"_C" {:desc "Change to end of line, black-hole register"})

(map :n :J "mzJ`z" {:desc "Join lines, keep cursor position"})

;; similar to vmap but only for visual mode - NOT select mode
;; maintains the currently visual selection between invocations of '<' and '>'
(map :x "<" :<gv {:desc "Indent left, keep selection"})
(map :x ">" :>gv {:desc "Indent right, keep selection"})

;; inspect the current position
(map :n :<leader>i #(vim.show_pos)
     {:desc "Inspect position (treesitter/syntax)"})

;; <c-k> escape sequences.
(map :i :<c-k> :<esc> {:desc "Escape insert mode"})
(map :c :<c-k> :<c-c> {:desc "Cancel cmdline"})
(map :t :<c-k> "<c-\\><c-n>" {:desc "Exit terminal mode"})

;; tab commands.
(map :n :<leader>tn #(vim.cmd {:cmd :tabnew}) {:desc "Create a new tab"})
(map :n "]r" #(vim.cmd {:cmd :tabnext}) {:desc "Go to next tab"})
(map :n "[r" #(vim.cmd {:cmd :tabprev}) {:desc "Go to prev tab"})

;;; Diagnostics

(vim.diagnostic.config {:signs {:text {vim.diagnostic.severity.ERROR "×"
                                       vim.diagnostic.severity.WARN "!"
                                       vim.diagnostic.severity.INFO "✳︎"
                                       vim.diagnostic.severity.HINT "?"}}
                        :virtual_lines true
                        :virtual_text false
                        :underline true
                        ;; when multiple diagnostics land on a line, the highest-severity
                        ;; sign wins instead of whichever is last in the list.
                        :severity_sort true
                        :float {:border :single :focusable false :source true}})

;;; LSP

;; Servers whose organizeImports code action runs on save, alongside conform's
;; formatting. gopls's action adds missing imports and drops unused ones,
;; buf_ls's and tsc's drop unused ones, and ruff's and biome's only sort.
(local organize-imports-on-save {:gopls true
                                 :buf_ls true
                                 :tsc true
                                 :ruff true
                                 :biome true})

;; Requested synchronously so the edit lands before the write.
;; https://go.dev/gopls/editor/vim#neovim-imports
(fn organize-imports [client buf]
  ;; biome and tsc sort imports differently, and biome flags any other order,
  ;; so biome's wins where both are attached.
  (when (not (and (= client.name :tsc)
                  (next (vim.lsp.get_clients {:bufnr buf :name :biome}))))
    (let [params (vim.lsp.util.make_range_params 0 client.offset_encoding)]
      (set params.context {:only [:source.organizeImports] :diagnostics []})
      (let [res (client:request_sync :textDocument/codeAction params 3000 buf)]
        (each [_ action (ipairs (or (?. res :result) []))]
          ;; ruff and biome leave the edit out until the action is resolved.
          (let [action (if (and (not action.edit)
                                (client:supports_method :codeAction/resolve))
                           (?. (client:request_sync :codeAction/resolve action
                                                    3000 buf)
                               :result)
                           action)]
            (when (?. action :edit)
              (vim.lsp.util.apply_workspace_edit action.edit
                                                 client.offset_encoding))))))))

(fn lsp-attach [{: buf :data {: client_id}}]
  (local client (vim.lsp.get_client_by_id client_id))
  ;; NOTE: Formatting is handled by conform.
  (when (client:supports_method :textDocument/codeAction)
    (map :n :gro #(vim.lsp.buf.code_action {:context {:only [:source.organizeImports]}
                                            :apply true})
         {: buf :desc "Organize Imports"}))
  (when (. organize-imports-on-save client.name)
    (let [group (vim.api.nvim_create_augroup (.. :organize-imports- client.name)
                                             {:clear false})]
      (vim.api.nvim_clear_autocmds {: group : buf})
      (vim.api.nvim_create_autocmd :BufWritePre
                                   {: group
                                    : buf
                                    :callback #(organize-imports client buf)})))
  (when (client:supports_method :textDocument/inlayHint)
    (vim.lsp.inlay_hint.enable true {:bufnr buf}))
  (when (client:supports_method :textDocument/documentHighlight)
    (let [augroup-id (vim.api.nvim_create_augroup :lsp-document-highlight
                                                  {:clear false})]
      (vim.api.nvim_create_autocmd [:CursorHold :CursorHoldI :InsertLeave]
                                   {:group augroup-id
                                    : buf
                                    :callback vim.lsp.buf.document_highlight})
      (vim.api.nvim_create_autocmd [:CursorMoved :InsertEnter]
                                   {:group augroup-id
                                    : buf
                                    :callback vim.lsp.buf.clear_references})))
  (when (client:supports_method :textDocument/foldingRange)
    ;; [0] scopes this window option to the buffer.
    (tset vim.wo (vim.api.nvim_get_current_win) 0 :foldexpr vim.lsp.foldexpr))
  ;; :bufnr only — also passing :client_id sets the marker on the client rather
  ;; than the buffer, and buffers default to disabled, so nothing turns on.
  (when (client:supports_method :textDocument/codeLens)
    (vim.lsp.codelens.enable true {:bufnr buf}))
  (when (client:supports_method :textDocument/completion)
    (vim.lsp.completion.enable true client.id buf {:autotrigger true})
    (map :i :<C-space> vim.lsp.completion.get
         {: buf :desc "Manually trigger completion"}))
  (map :n :gD vim.lsp.buf.declaration {: buf :desc "Go to declaration"}))

(vim.api.nvim_create_autocmd :LspAttach
                             {:group (vim.api.nvim_create_augroup :lsp-attach
                                                                  {})
                              :callback lsp-attach})

(local schemastore (require :schemastore))

;; Returns an LSP cmd function that runs `<name> server` from the workspace's
;; .venv when the tool is installed there (e.g. as a pinned dev dependency, so
;; diagnostics match CI), falling back to the global binary otherwise.
(fn venv-cmd [name]
  (fn [dispatchers config]
    (let [venv-bin (and config.root_dir (.. config.root_dir :/.venv/bin/ name))
          bin (if (and venv-bin (vim.uv.fs_stat venv-bin)) venv-bin name)]
      (vim.lsp.rpc.start [bin :server] dispatchers))))

;; ts_query_ls validates node names against the installed parser on its own,
;; but capture, predicate and directive names come from its configuration --
;; with none, a typo'd `@injection.contnet` or `#nonsense?` passes silently.
;; nvim-treesitter ships the canonical Neovim set in its own .tsqueryrc.json,
;; so read that at startup rather than keeping a copy here to drift from it.
;;
;; Found via vim.pack.get rather than nvim_get_runtime_file, which returns
;; nvim-treesitter-context's .tsqueryrc.json first.
(fn tsqueryrc-settings []
  ;; {:info false} skips a per-plugin Git lookup that costs ~240ms.
  (let [[pack] (vim.pack.get [:nvim-treesitter] {:info false})
        path (.. pack.path :/.tsqueryrc.json)]
    (if (vim.uv.fs_stat path)
        (vim.fn.json_decode (vim.fn.readfile path))
        {})))

;; Servers are configured by nvim-lspconfig; see
;; https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#<name>.
;; fennel_ls reads ./flsproject.fnl.
(local default-servers [:bashls
                        :biome
                        :buf_ls
                        :clojure_lsp
                        :csskit
                        :docker_language_server
                        :fennel_ls
                        :helm_ls
                        :janet_lsp
                        :just
                        :postgres_lsp
                        :rumdl
                        :rust_analyzer
                        :tilt_ls
                        :tombi])

(local server-settings
       {:gopls {;; https://go.dev/gopls/daemon
                :cmd [:gopls :-remote=auto]
                :settings {:gopls {;; Tree-sitter tells keywords apart (`return`,
                                   ;; `import`, `map`) and highlights escapes within
                                   ;; strings; gopls's tokens for both are coarser
                                   ;; and would cover that.
                                   ;; https://go.dev/gopls/settings#semantictokentypes-mapstringbool
                                   :semanticTokenTypes {:keyword false
                                                        :string false}
                                   ;; https://github.com/golang/tools/blob/master/gopls/doc/inlayHints.md
                                   :hints {:constantValues true
                                           :ignoredError true}
                                   ;; https://go.dev/gopls/settings#vulncheck-enum
                                   :vulncheck :Imports}}}
        ;;; https://github.com/b0o/SchemaStore.nvim#usage
        :jsonls {:settings {:json {:schemas (schemastore.json.schemas)
                                   :validate {:enable true}}}
                 :filetypes [:json :jsonc :json5]}
        :yamlls {:settings {:yaml {:schemas (schemastore.yaml.schemas)
                                   :schemaStore {:enable false :url ""}}}}
        ;; Hover for builtins shells out to `__fish_print_help`, which runs
        ;; `man` -- and `man` honors MANPAGER even when writing to a pipe, so the
        ;; inherited `nvim +Man!` would block the request forever.
        :fish_lsp {:cmd_env {:MANPAGER :cat}}
        ;; golangci-lint runs only in projects that configure it, with
        ;; whichever version the project puts on $PATH.
        ;; https://golangci-lint.run/docs/configuration/file/
        :golangci_lint_ls {:root_dir (fn [buf on-dir]
                                       (let [root (vim.fs.root buf
                                                               [:.golangci.yml
                                                                :.golangci.yaml
                                                                :.golangci.toml
                                                                :.golangci.json])]
                                         (when (and root
                                                    (= 1
                                                       (vim.fn.executable :golangci-lint)))
                                           (on-dir root))))}
        :ruff {:cmd (venv-cmd :ruff)}
        :lua_ls {:settings {:Lua {:runtime {:version :LuaJIT}
                                  :workspace {:checkThirdParty false
                                              :library [vim.env.VIMRUNTIME]}}}}
        :ty {:cmd (venv-cmd :ty)}
        ;; tsc's formatter applies a style no project chose; TypeScript projects
        ;; pick their own, and biome's server formats wherever a project is
        ;; configured for it.
        :tsc {:on_init (fn [client]
                         (set client.server_capabilities.documentFormattingProvider
                              false)
                         (set client.server_capabilities.documentRangeFormattingProvider
                              false))}
        :ts_query_ls {:settings (tsqueryrc-settings)}
        :gh_actions_ls {:filetypes [:yaml.github-actions]}
        ;; https://github.com/stefanvanburen/cells
        :cells {:cmd [:cells :serve] :filetypes [:cel]}
        ;; https://github.com/Latias94/merman/tree/main/crates/merman-lsp
        ;; Its semantic tokens come from a tree-sitter parser too, and would
        ;; cover the highlights from mine.
        :merman {:cmd [:merman-lsp]
                 :filetypes [:mermaid :markdown]
                 :on_init (fn [client]
                            (set client.server_capabilities.semanticTokensProvider
                                 nil))}
        ;; https://ewhauser.github.io/shuck/docs/editors/
        :shuck {:cmd [:shuck :server]
                :filetypes [:sh :bash :zsh]
                :root_markers [".shuck.toml" "shuck.toml" ".git"]}
        :zizmor {:filetypes [:yaml :yaml.github-actions]}
        ;; https://docs.syntaqlite.com/v0.2.15/getting-started/other-editors/
        :syntaqlite {:cmd [:syntaqlite :lsp]
                     :filetypes [:sql]
                     :root_markers [:syntaqlite.toml :.git]}})

(vim.lsp.config "*" {:root_markers [:.git]})
(each [server settings (pairs server-settings)]
  (vim.lsp.config server settings))

(vim.lsp.enable (vim.list_extend (vim.tbl_keys server-settings) default-servers))
