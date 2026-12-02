/-  urui
/+  shell=urui-shell, ucfg=urui-config, ujs=urui-js, ufiles=urui-files
/+  ucss=urui-css, uace=urui-ace, locations=quiz-files
/*  client  %js  /web/quiz/js
/*  runs  %js  /web/quiz-runs/js
/*  favicon  %png  /favicon/png
|%
  ::  Document workbench. urui owns editors, files, dialogs and persistence.
  ::
++  config
  ::  urui app config: identity, layout, slots, shortcuts, help URL, Ace
  ::  assets and the file store.
  ^-  app-config:urui
  :*  [%quiz 'Quiz' '/apps/quiz' 'quiz.session' 2]
      [350 150 180 10 25 70 262.144]
      slots
      shortcuts
      ~[[%ready 'Ready'] [%loading 'Loading'] [%failed 'Failed']]
      `'/docs/d/quiz/'
      :*  '/apps/quiz/ace'  'quizAceAssets'  '1.44.0'
          'ace/mode/hoon'  'ace/theme/github'  'ace/theme/monokai'
          :~  'ace/ext/beautify'  'ace/ext/prompt'
              'ace/ext/searchbox'  'ace/ext/settings_menu'
          ==
          |
      ==
      %columns  &  `files
      ~[['property-copy' 'Copy to clipboard']]
  ==
::
++  shortcuts
  ::  F1 and F2 displace Ace's command palette and fold widget; the
  ::  palette stays reachable at Ctrl-, and folds at Alt-F2.  F5 runs,
  ::  as it does in obelisk.
  ::
  ::  The file chords are urui's, registered from the store's name.
  ::  Alt-O rather than Ctrl-O for Open: Ctrl-O is free in Ace's
  ::  Windows/Linux table but taken by Vim in both insert and normal
  ::  mode, and the editor can be switched to Vim in Settings.  Alt-C
  ::  rather than Ctrl-Shift-C for Copy, which Chromium keeps for its
  ::  element inspector.  Both are %no-editor, so Ctrl-C and its
  ::  neighbours keep their ordinary meaning while editing.
  ^-  (list shortcut:urui)
  :~  ['F1' 'help' %always %override `'Help']
      ['F2' 'settings' %always %override `'Settings']
      ['F5' 'run' %no-editor %free `'Run the selected property']
      ['Ctrl-S' 'save:property' %always %free `'Save the document']
      ['Ctrl-Shift-S' 'save-as:property' %always %free `'Save as a new file']
      ['Alt-O' 'open:property' %no-editor %free `'Open a saved document']
      ['Alt-C' 'copy:property' %no-editor %free `'Copy the document']
  ==
::
++  slots
  ::  Session state the browser keeps: urui's layout, plus the Clay
  ::  context and selected run.
  ^-  (list slot:urui)
  :~  ['paneWidth' %urui %scalar ~]
      ['paneHeight' %urui %scalar ~]
      ['explorerWidth' %urui %scalar ~]
      ['explorerOpen' %urui %scalar ~]
      ['explorerView' %urui %scalar ~]
      ['explorerOrder' %urui %record ~]
      ['paneBands' %urui %record ~]
      ['panePaths' %urui %record ~]
      ['docsTabs' %urui %tabs ~]
      ['nextDocs' %urui %next ~]
      ['refTabs' %urui %tabs ~]
      ['nextRef' %urui %next ~]
      ['propertyTabs' %urui %tabs `%property]
      ['activePropertyTabId' %urui %active `%property]
      ['nextPropertyTab' %urui %next `%property]
      ['preferences.theme' %urui %scalar ~]
      ['preferences.layout' %urui %scalar ~]
      ['preferences.keybindings' %urui %scalar ~]
      ['resultOpen' %urui %scalar ~]
      ['fileTrees' %urui %record ~]
      ['clayContext' %app %record ~]
      ['clayTree' %app %record ~]
      ['runSelection' %app %scalar ~]
  ==
::
++  files
  ::  One document kind, property documents and suites, plus txt and md
  ::  files when tracked, all in Clay as /clay/<desk>/<case>: writable
  ::  at `now`, read-only at a revision.  Clay source draws its own tree,
  ::  so urui browses none.
  ^-  files:urui
  :*  '/apps/quiz/files'
      :~  :*  name=%property
              noun='Property or suite'
              untitled='Untitled'
              starter=starter
              roots=~[[/clay ~[%hoon %txt %md] ~ &]]
              preview=~
              actions=~[%open %save %save-as %copy %ref]
              refs=&
              share=~
              ::  kinds: quiz.js offers txt and md only while tracked
              :~  [%hoon 'Property or suite (.hoon)' starter]
                  [%txt 'Text (.txt)' '']
                  [%md 'Markdown (.md)' '']
              ==
              modes=~[[%txt 'ace/mode/text'] [%md 'ace/mode/text']]
              live=&
          ==
      ==
      ~
  ==
::
++  starter
  ::  A new document: the smallest passing property. It imports the
  ::  engine, so it is a property document and can be saved.
  ^-  @t
  %-  of-wain:format
  :~  '/+  engine=quiz-engine'
      '|%'
      '++  fate'
      '  |=  n=@ud'
      '  =(n (add 0 n))'
      '--'
  ==
::
++  file-policy
  ::  urui's policy with Hoon stored as cord, txt and md as urui stores
  ::  them, 512 KiB files, and quiz's /clay locations.  Only Hoon and the
  ::  `tracked` marks are admitted, so an untracked mark is refused
  ::  before Clay is asked; Hoon must be a property document, suite or
  ::  quiz suite (+admitted:locations).
  |=  tracked=(list @tas)
  ^-  policy:ufiles
  =/  policy  (make-policy:ufiles files /data |)
  =/  marks=(list @tas)  [%hoon tracked]
  %=  policy
    codecs  [[%hoon %cord] stock-codecs:ufiles]
    max-bytes  524.288
    locate  `locate:locations
    roots  (turn roots.policy |=(=root:urui root(marks marks)))
    admit  `admitted:locations
  ==
::
++  pinned
  ::  A band pinned open, with no hide toggle.
  |=  [name=@tas item=band-item:urui]
  ^-  band:urui
  [name [~ & ''] item]
::
++  reference-pane
  ::  Two explorer views, which quiz.js draws: Properties and suites
  ::  shows %quiz, Desks any other desk.
  ^-  pane:urui
  :*  %reference  'explorer-pane'  'Quiz explorer'  %read-only  ~
      :~  %+  pinned  %tabs
          :-  %tabs
          :~  :*  %views  'Explorer'  %views  ~
                  ~[[%properties 'Properties and suites'] [%apps 'Desks']]
                  ~  |  &
              ==
          ==
          (pinned %body [%panel 'explorer-body' ~ ~])
      ==
  ==
::
++  editor-pane
  ::  Document tabs, editor, source location and run controls.
  ^-  pane:urui
  :*  %editor  'editor-pane'  'Document editor'  %read-write  `%property
      :~  %+  pinned  %tabs
          :-  %tabs
          ~[[%document 'Documents' %documents `%property ~ `'New document' & &]]
          (pinned %head [%heading `'Document' `'source-status' ~])
          %+  pinned  %controls
          :-  %controls
          :~  ;span#document-location
                =aria-live  "polite"
                ; New document
              ==
          ==
          %+  pinned  %run-controls
          [%controls ~[;div#run-controls;]]
          %+  pinned  %body
          :*  %panel  'editor-body'
              `['quiz-editor' 'Hoon source' 'ace/mode/hoon']  ~
          ==
      ==
  ==
::
++  result-pane
  ::  Run history and details, which quiz-runs.js fills; for a txt or md
  ::  tab, urui's live preview covers them with the text or rendered
  ::  Markdown.
  ^-  pane:urui
  :*  %result  'result-pane'  'Run results'  %read-only  ~
      :~  (pinned %head [%heading `'Run results' ~ ~])
          %+  pinned  %body
          :-  %panel
          :*  'result-body'  ~
              :~  ;div#quiz-runs;
                  ;p#quiz-error(role "alert", hidden "");
              ==
          ==
      ==
  ==
::
++  help
  ::  Fallback help when %docs is absent; the live docs load in place.
  ^-  marl
  :~  ;div#fallback-help-content
        ;p: Install %docs for the full Quiz help and reference.
        ;h2: Start here
        ;p: In %quiz, examples/props holds passing properties.
        ;p: examples/failing holds failing cases; tests/examples, suites.
        ;p: Run 01-success; inspect 03-crash at zero.
        ;h2: Properties and suites, Desks
        ;p: Properties and suites shows %quiz; Desks, any other desk.
        ;p: Pick a revision; now is the desk's current files.
        ;p: At now Save writes into that desk; a revision is read-only.
        ;p: Only property documents, suites and quiz suites open or save.
        ;p: Settings can track .txt and .md files too; they preview.
        ;p: Use + for a new property. Save As keeps another copy.
        ;p: Unsaved tabs and editor selections are restored in this browser.
        ;h2: Runs
        ;p: Draft runs use the editor; saved runs use the pinned revision.
        ;p: After saving, choose Use latest revision for the saved version.
        ;p: Blank overrides use document conf. Read document conf previews it.
        ;p: Replay keeps seed and context. Rerun repeats the request.
        ;p: Counters come from the ship; stale results retain their source.
        ;h2: Shortcuts
        ::  from the same table the dispatcher reads, so the two cannot
        ::  disagree
        ;+  (shortcut-list:shell shortcuts)
        ;p: On macOS use Command for Ctrl.
        ;p
          ; Replay and cancel have no chord: they act on a selected run,
          ; not on the document.
        ==
        ;p: Ace supports search, undo, redo and optional Vim keys in Settings.
      ==
      ;div#docs-help-content.docs-help-content(hidden "")
        ;nav#docs-help-nav.docs-help-nav(aria-label "Quiz documentation")
          ;p: Loading documentation…
        ==
      ==
  ==
::
++  spec
  ::  The whole shell: header, panes, help, styles, scripts and Settings.
  ^-  shell-spec:urui
  =/  favicon-url=tape
    "/apps/quiz/favicon.png?v={(trip (scot %uv (mug favicon)))}"
  :*  config
      ~[;h1.app-title:"Quiz"]
      :~  ;nav.toolbar(aria-label "Quiz controls")
            ;+  settings-button:shell
            ;+  help-button:shell
          ==
      ==
      [reference-pane editor-pane result-pane]
      help  ~  ~[css]
      :~  '/apps/quiz/ace/ace.js'
          '/apps/quiz/ace/config.js'
          '/apps/quiz/ace/mode-hoon.js'
          '/apps/quiz/ace/theme-github.js'
          '/apps/quiz/ace/theme-monokai.js'
          '/apps/quiz/ace/ext-beautify.js'
          '/apps/quiz/ace/ext-prompt.js'
          '/apps/quiz/ace/ext-searchbox.js'
          '/apps/quiz/ace/ext-settings_menu.js'
          '/apps/quiz/app.js'
      ==
      ~[;link(rel "icon", type "image/png", href "{favicon-url}");]
      settings
  ==
::
++  settings
  ::  Ship-wide CPU time limits and tracked marks, appended to urui's
  ::  Settings dialog.  quiz.js loads them from and saves them to %quiz
  ::  when Settings closes.
  ^-  marl
  :~  ;fieldset#quiz-limits.settings-field
        ;legend.settings-label: Quiz CPU time limits (seconds)
        ;label.preference
          ;span: Property call
          ;input#quiz-limit-call(type "number", min "1", max "3600");
        ==
        ;label.preference
          ;span: Draft build
          ;input#quiz-limit-build(type "number", min "1", max "3600");
        ==
        ;label.preference
          ;span: Suite arm
          ;input#quiz-limit-arm(type "number", min "1", max "3600");
        ==
        ;p#quiz-limits-state(role "status"): Loading limits…
      ==
      ;fieldset#quiz-tracked.settings-field
        ;legend.settings-label: Track mark files:
        ;label.preference
          ;input#quiz-track-txt(type "checkbox");
          ;span: .txt
        ==
        ;label.preference
          ;input#quiz-track-md(type "checkbox");
          ;span: .md
        ==
        ;p#quiz-tracked-state(role "status"): Loading tracked marks…
      ==
  ==
::
++  page
  ::  The workbench HTML.
  ^-  @t
  (crip (en-xml:html (build:shell spec)))
::
++  ace-config
  ::  Ace's loader configuration, from config's Ace spec.
  ^-  @t
  =/  cfg  config
  (config-js:uace ace-spec.cfg)
::
++  css
  ::  urui's shared styles, then quiz's own.
  ^-  @t
  %+  rap  3
  :~  (compose:ucss ~[%tokens %controls %shell %explorer %tabs %dialogs])
      '''
      #result-pane { flex-direction: column; }
      #result-pane > .pane-header {
        flex: 0 0 2.55rem;
        flex-wrap: nowrap;
        height: 2.55rem;
        min-height: 2.55rem;
        padding: 0 .75rem;
      }
      #result-collapse { height: 2.25rem; width: 2.25rem; }
      #settings-modal .settings-card > .settings-field {
        margin-top: 1rem;
      }
      #run-controls { display: grid; grid-template-columns: 1fr 1fr;
        gap: .5rem; padding: .75rem; flex: 0 0 auto;
        max-height: 45vh; overflow: auto; }
      #run-controls { width: 100%; }
      #run-controls label { font-size: .8rem; min-width: 0; }
      #run-controls input, #run-controls select { width: 100%; }
      #run-controls p, #run-toolbar { grid-column: 1 / -1; margin: 0; }
      #run-toolbar, #result-actions { display: flex; gap: .4rem;
        flex-wrap: wrap; }
      #run-source-note, #run-settings-note, #run-message {
        font-size: .8rem; white-space: pre-wrap; }
      #run-history { display: flex; gap: .3rem; flex-wrap: wrap;
        max-height: 9rem; overflow: auto; margin: .75rem 0; }
      #run-detail pre { white-space: pre-wrap; overflow-wrap: anywhere;
        max-height: 18rem; overflow: auto; font-size: .8rem; }
      #run-detail h2 { font-size: 1rem; }
      #run-detail h3 { font-size: .9rem; }
      #run-detail p, #runs-connection { font-size: .85rem; }
      #run-stale { font-weight: bold; }
      #run-controls [disabled] { opacity: .6; }
      #quiz-editor { height: 100%; min-height: 12rem; }
      #document-location { overflow-wrap: anywhere; color: var(--muted); }
      #properties-panel:not([hidden]), #apps-panel:not([hidden]) {
        display: flex; flex-direction: column; }
      .clay-controls { padding: .75rem .75rem 0; }
      .clay-controls label { display: block; margin: .5rem 0; }
      .clay-desk-name { margin: .5rem 0; font-weight: 600; }
      .clay-state { margin: .5rem 0 0; }
      .clay-controls select { width: 100%; }
      .clay-case { display: inline-flex; align-items: stretch;
        gap: .15rem; }
      .clay-case-field { flex: 0 0 auto; display: inline-flex;
        align-items: center; box-sizing: border-box;
        border: 1px solid var(--border); border-radius: 3px;
        padding: 0 .5ch; font-variant-numeric: tabular-nums; }
      .clay-case-field:focus-within { outline: 1px solid var(--accent); }
      .clay-now { color: #16a34a; flex: 0 0 auto; }
      :root[data-effective-theme='dark'] .clay-now { color: #4ade80; }
      .clay-case input { flex: 1 1 auto; min-width: 0; width: 0; border: 0;
        padding: .2rem 0; background: transparent; color: inherit;
        font: inherit; text-align: right; outline: none; }
      .clay-case button { font: inherit; padding: 0 .4rem; min-width: 0;
        line-height: 1; }
      .clay-state { font-size: .85rem; color: var(--muted); }
      #properties-tree, #apps-tree { flex: 1 1 auto; height: auto; }
      .clay-tree { display: grid; gap: .1rem; }
      .clay-row { display: flex; align-items: center; min-width: 0; }
      .clay-row:hover { background: var(--background); }
      .clay-toggle { flex: 1 1 auto; min-width: 0; overflow: hidden;
        text-overflow: ellipsis; white-space: nowrap; text-align: left;
        border: 0; background: transparent; color: inherit; font: inherit;
        padding: .15rem .25rem; cursor: pointer; }
      .clay-toggle::before { content: '▸'; display: inline-block;
        width: 1em; }
      .clay-toggle[aria-expanded="true"]::before { content: '▾'; }
      .clay-kids { padding-left: .85rem; }
      .clay-kids[hidden] { display: none; }
      .clay-empty { margin: .2rem 0 .2rem 1.25rem; color: var(--muted); }
      .clay-tree .file-tree-file { padding-left: 1.25rem; }
      .clay-tree .file-tree-file[data-role="suite"]::after {
        content: " (suite)"; color: var(--muted); }
      .clay-tree .file-tree-file[data-role="quiz-suite"]::after {
        content: " (quiz suite)"; color: var(--muted); }
      #result-body { padding: 1rem; overflow: auto; }
      #quiz-error { color: var(--danger); white-space: pre-wrap; }
      .quiz-off { display: none !important; }
      #live-preview .text-view { font-size: .85rem; }
      '''
      (compose:ucss ~[%responsive])
  ==
::
++  javascript
  ::  The served app.js: config, urui runtime, runs view, client.
  ^-  @t
  (rap 3 ~[(emit:ucfg spec) core:ujs runs client])
--
