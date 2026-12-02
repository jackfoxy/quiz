/-  urui, app=quiz-app
/+  ufiles=urui-files, build=quiz-build
|%
::
++  unindexed
  ::  The refusal for a Hoon file that is not a property document,
  ::  suite or quiz suite.
  ^-  failure:ufiles
  %^  fail:ufiles  %unindexed  400
  'only property documents, suites and quiz suites can be opened or saved'
::
++  admitted
  ::  Why urui's file wire refuses `rel` holding `text`, or ~: Hoon must
  ::  be a property document, suite or quiz suite.  Which marks may be
  ::  opened at all is the policy's roots (+file-policy:quiz-web).
  |=  [rel=path text=@t]
  ^-  (unit failure:ufiles)
  ?.  =(%hoon (rear rel))  ~
  ?^  (role-of text)  ~
  `unindexed
::
++  properties
  ::  Hoon files on `desk` at `revision` that are property documents,
  ::  suites or quiz suites (see +role-of), and every file of a tracked
  ::  mark, as workbench paths under /clay with their role. The Clay
  ::  source view lists these.
  |=  [bol=bowl:gall desk=@tas revision=@ud =tracked:app]
  ^-  (each (list [path role]) failure:ufiles)
  ::  a-co, not scot: +locate parses the revision with +dem, so no dots.
  =/  scope=path  /clay/[desk]/(crip (a-co:co revision))
  =/  where  (locate bol scope)
  ?:  ?=(%.n -.where)  where
  =/  tomb  ~[(scot %p our.bol) %$ (scot %da now.bol) %tomb]
  =/  found
    %-  mule
    |.
    %+  murn  (browse-paths:ufiles p.where)
    |=  sub=path
    ^-  (unit [path role])
    ?~  sub  ~
    =/  mark=@ta  (rear sub)
    =/  kept  (find ~[mark] ~(tap in tracked))
    ?.  |(=(%hoon mark) ?=(^ kept))  ~
    =/  beam  (en-beam beak.p.where (weld rel.p.where sub))
    ?.  .^(? %cx (weld tomb beam))  ~
    ?^  kept  `[(weld scope sub) ?:(=(%md mark) %md %txt)]
    =/  text  (from-stored:ufiles %text .^(* %cq beam))
    ?~  text  ~
    =/  role  (role-of u.text)
    ?~(role ~ `[(weld scope sub) u.role])
  ?:  ?=(%.n -.found)
    [%.n (fail-with:ufiles %internal 500 'clay browse failed' p.found)]
  [%.y p.found]
::
+$  role  ?(%property %suite %quiz-suite %txt %md)
::
++  quiz-libs
  ::  Libraries whose import, beside /lib/test, makes a quiz suite.
  ^-  (list path)
  ~[/lib/quiz/hoon /lib/quiz-auto/hoon /lib/quiz-engine/hoon]
::
++  role-of
  ::  A property document, else a suite, else neither. Both are read from
  ::  the prelude's imports: a property imports quiz-engine and declares
  ::  `++  fate`; a suite imports /lib/test and has a `++  test-` arm, and
  ::  is a quiz suite when it also imports a quiz library.
  |=  text=@t
  ^-  (unit role)
  =/  libs=(set path)  (silt (imports text))
  ?:  &((~(has in libs) /lib/quiz-engine/hoon) (has-arm '++  fate' text))
    `%property
  ?.  &((~(has in libs) /lib/test/hoon) (has-arm '++  test-' text))
    ~
  ?.  (lien quiz-libs ~(has in libs))  `%suite
  `%quiz-suite
::
++  imports
  ::  The libraries the prelude imports, under any face. Only whole lines
  ::  within the first prelude-bytes are parsed.
  |=  text=@t
  ^-  (list path)
  =/  lines=wain  (to-wain:format (end [3 prelude-bytes] text))
  =?  lines  (gth (met 3 text) prelude-bytes)  (snip lines)
  =/  parsed  (header-rule:build [1 1] (trip (of-wain:format lines)))
  ?~  q.parsed  ~
  (turn p.u.q.parsed |=(dep=dependency:build path.dep))
::
++  has-arm
  ::  Whether a line at column 0 is `++  fate` alone or before a space
  ::  (`head` is `'++  fate'`), or starts with `head` when that ends in a
  ::  hyphen (`'++  test-'`). Textual; the build still type-checks.
  |=  [head=@t text=@t]
  ^-  ?
  =/  size  (met 3 head)
  =/  prefix  =('-' (cut 3 [(dec size) 1] head))
  %+  lien  (to-wain:format text)
  |=  line=@t
  ?:  prefix  =(head (end [3 size] line))
  |(=(head line) =((cat 3 head ' ') (end [3 +(size)] line)))
::
++  prelude-bytes
  ::  Far longer than any real prelude; no need to read a whole file.
  4.096
::
++  locate
  ::  Every workbench path is /clay/<desk>/<case>/<path>. At `now` it is
  ::  the desk's current files, writable; at a revision number it is
  ::  pinned and read-only.
  |=  [bol=bowl:gall rel=path]
  ^-  (each location:ufiles failure:ufiles)
  ?.  ?=([%clay @ @ *] rel)
    [%.n (fail:ufiles %context 400 'select a desk and revision')]
  =/  desk  i.t.rel
  ?:  =(%now i.t.t.rel)
    =/  pinned  (pin:build our.bol desk [%da now.bol] now.bol)
    ?:  ?=(%.n -.pinned)
      [%.n (fail:ufiles %context 404 code.p.pinned)]
    [%.y [[our.bol desk.p.pinned [%da now.bol]] t.t.t.rel &]]
  =/  revision  (rush i.t.t.rel dem)
  ?~  revision
    [%.n (fail:ufiles %context 400 'revision must be now or a decimal number')]
  =/  pinned  (pin:build our.bol desk [%ud u.revision] now.bol)
  ?:  ?=(%.n -.pinned)
    [%.n (fail:ufiles %context 404 code.p.pinned)]
  =/  ctx  p.pinned
  [%.y [[our.ctx desk.ctx [%ud revision.ctx]] t.t.t.rel |]]
--
