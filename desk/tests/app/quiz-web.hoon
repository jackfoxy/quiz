/-  app=quiz-app
/+  *test, codec=quiz-json, web=quiz-web, engine=quiz-engine, build=quiz-build
/+  job=quiz-job, ufiles=urui-files, qfiles=quiz-files
/=  agent  /lib/quiz-web-agent
/=  packaged  /app/quiz-web
|%
::
++  bol
  ^-  bowl:gall
  %*  .  *bowl:gall
    our  ~zod
    src  ~zod
    dap  %quiz-web
    byk  [~zod %quiz %da ~2026.10.15]
    now  ~2026.10.15
  ==
::
++  request
  |=  [method=method:http url=@t body=(unit octs)]
  ^-  inbound-request:eyre
  %*  .  *inbound-request:eyre
    authenticated  &
    request
      %*  .  *request:http
        method  method
        url  url
        body  body
        header-list  ~[['content-type' 'application/json']]
      ==
  ==
::
++  poke
  |=  req=inbound-request:eyre
  (on-poke:~(. agent bol) %handle-http-request !>(['request' req]))
::
++  api
  |=  body=@t
  (poke (request %'POST' '/apps/quiz/api' `(as-octs:mimes:html body)))
::
++  header
  |=  cards=(list card:agent:gall)
  ^-  response-header:http
  =/  found  (skim cards |=(c=card:agent:gall ?=([%give %fact * *] c)))
  ?>  ?=(^ found)
  =/  card  i.found
  ?>  ?=([%give %fact * %http-response-header *] card)
  !<(response-header:http q.cage.p.card)
::
++  status
  |=  cards=(list card:agent:gall)
  ^-  @ud
  status-code:(header cards)
::
++  response-body
  |=  cards=(list card:agent:gall)
  ^-  @t
  =/  found
    %+  skim  cards
    |=(c=card:agent:gall ?=([%give %fact * %http-response-data *] c))
  ?>  ?=(^ found)
  =/  card  i.found
  ?>  ?=([%give %fact * %http-response-data *] card)
  q:(need !<((unit octs) q.cage.p.card))
::
++  test-bind-and-reload
  ^-  tang
  =/  a  ~(. agent bol)
  =/  initial  on-init.a
  =/  loaded  (on-load.a !>([%0 ~]))
  =/  pending  a(api.state `['request' ~2026.10.15 [%poke ~]])
  ;:  weld
    (expect !>(=(-.initial -.loaded)))
    (expect-eq !>([%0 ~]) on-save.pending)
    (expect-eq !>(~) !>(api.state:+.loaded))
  ==
::
++  test-remote-poke-denied
  ^-  tang
  =/  bowl  bol
  %-  expect-fail
  |.  (on-poke:~(. agent bowl(src ~nec)) %handle-http-request !>(~))
::
++  test-guest-watch-and-forged-auth
  ^-  tang
  =/  bowl  bol
  =/  a  ~(. agent bowl(src ~nec))
  =/  watched  (on-watch.a /http-response/request)
  =/  req  (request %'POST' '/apps/quiz/api' `[2 '{}'])
  =/  got  (on-poke.a %handle-http-request !>(['request' req]))
  ;:  weld
    (expect-eq !>(~) !>(-.watched))
    (expect-eq !>(401) !>((status -.got)))
  ==
::
++  test-assets-public
  ::  doc.toc is left out: see +test-docs-version.
  ^-  tang
  =/  urls=(list @t)
    :~  '/apps/quiz'  '/apps/quiz/'  '/apps/quiz/app.js?x=1'
        '/apps/quiz/favicon.png'
        '/apps/quiz/quiz.png'
        '/apps/quiz/ace/ace.js'  '/apps/quiz/ace/theme-github.js'
        '/apps/quiz/ace/theme-monokai.js'
        '/apps/quiz/ace/ext-beautify.js'  '/apps/quiz/ace/ext-prompt.js'
        '/apps/quiz/ace/ext-searchbox.js'
        '/apps/quiz/ace/ext-settings_menu.js'
        '/apps/quiz/ace/keybinding-vim.js'  '/apps/quiz/ace/license.txt'
    ==
  %-  zing
  %+  turn  urls
  |=  url=@t
  ^-  tang
  =/  req  (request %'GET' url ~)
  =/  got  (poke req(authenticated |))
  (expect-eq !>(200) !>((status -.got)))
::
++  test-asset-revalidation
  ^-  tang
  =/  req  (request %'GET' '/apps/quiz/app.js' ~)
  =.  authenticated.req  |
  =/  first  -:(poke req)
  =/  heads  headers:(header first)
  =/  tag  (need (get-header:http 'etag' heads))
  =/  again  -:(poke req(header-list.request ~[['if-none-match' tag]]))
  =/  stale  -:(poke req(header-list.request ~[['if-none-match' '"0v0"']]))
  =/  data
    %+  skim  again
    |=(c=card:agent:gall ?=([%give %fact * %http-response-data *] c))
  ?>  ?=([[%give %fact * %http-response-data *] ~] data)
  ;:  weld
    (expect-eq !>(200) !>((status first)))
    (expect-eq !>(`'no-cache') !>((get-header:http 'cache-control' heads)))
    (expect-eq !>(304) !>((status again)))
    (expect !>(=(~ !<((unit octs) q.cage.p.i.data))))
    (expect-eq !>(200) !>((status stale)))
  ==
::
++  test-docs-version
  ::  Only doc.toc names the docs version; app.js never does. GET doc.toc
  ::  is not exercised: its %cz scry at the test bowl's ship and case can
  ::  block, which no virtualization catches, and that kills `-test`.
  ::  The stamp itself is tested as +docs-versioned in urui-http.
  ^-  tang
  =/  req  (request %'GET' '/apps/quiz/app.js' ~)
  =/  js
    %+  get-header:http  'x-docs-version'
    headers:(header -:(poke req(authenticated |)))
  (expect-eq !>(~) !>(js))
::
++  test-auth-before-method-body-and-path
  ^-  tang
  =/  urls  ~['/apps/quiz/api' '/apps/quiz/files' '/apps/quiz/nope']
  %-  zing
  %+  turn  urls
  |=  url=@t
  ^-  tang
  =/  req  (request %'GET' url ~)
  =/  got  (poke req(authenticated |))
  (expect-eq !>(401) !>((status -.got)))
::
++  test-method-and-exact-routes
  ^-  tang
  =/  cases=(list [method=method:http url=@t code=@ud])
    :~  [%'GET' '/apps/quiz/api' 405]
        [%'GET' '/apps/quiz/files' 405]
        [%'POST' '/apps/quiz/app.js' 405]
        [%'GET' '/apps/quiz/app.js/nope' 404]
        [%'POST' '/apps/quiz/api/' 404]
        [%'POST' '/apps/quiz/files/nope' 404]
    ==
  %-  zing
  %+  turn  cases
  |=  [method=method:http url=@t code=@ud]
  ^-  tang
  =/  got  (poke (request method url ~))
  (expect-eq !>(code) !>((status -.got)))
::
++  test-body-bound-and-length
  ^-  tang
  =/  a  (poke (request %'POST' '/apps/quiz/api' `[524.289 0]))
  =/  b  (poke (request %'POST' '/apps/quiz/api' `[1 0]))
  =/  c  (poke (request %'POST' '/apps/quiz/files' `[0 (bex 4.194.304)]))
  ;:  weld
    (expect-eq !>(413) !>((status -.a)))
    (expect-eq !>(400) !>((status -.b)))
    (expect-eq !>(413) !>((status -.c)))
  ==
::
++  test-content-type
  ^-  tang
  =/  req  (request %'POST' '/apps/quiz/api' `[2 '{}'])
  =/  got  (poke req(header-list.request ~))
  (expect-eq !>(415) !>((status -.got)))
::
++  test-invalid-api-input
  ^-  tang
  =/  bodies=(list @t)
    :~  ''  '{'  'null'  '[]'  '{}'  '{"op":"unknown"}'
        '{"op":"status","id":-1}'
        '{"op":"status","id":1.5}'
        '{"op":"status","id":"1e3"}'
        '{"op":"run","source":{"kind":"other"}}'
    ==
  %-  zing
  %+  turn  bodies
  |=  body=@t
  ^-  tang
  =/  got  (api body)
  (expect-eq !>(400) !>((status -.got)))
::
++  test-files-path-validation
  ^-  tang
  =/  text  '{"op":"load","path":["..","escape","hoon"]}'
  =/  got
    (poke (request %'POST' '/apps/quiz/files' `(as-octs:mimes:html text)))
  (expect-eq !>(400) !>((status -.got)))
::
++  test-files-render-markdown
  ::  Markdown renders on the file wire; the API no longer takes it.
  ^-  tang
  =/  text  '{"op":"markdown","text":"# Notes"}'
  =/  got
    (poke (request %'POST' '/apps/quiz/files' `(as-octs:mimes:html text)))
  =/  body=tape  (trip (response-body -.got))
  ;:  weld
    (expect-eq !>(200) !>((status -.got)))
    (expect !>(?=(^ (find "<h1>Notes</h1>" body))))
    (expect-eq !>(400) !>((status -:(api text))))
  ==
::
++  test-file-policy-admits-hoon-and-tracked-marks
  ::  An untracked mark is no file at all; md reads as cord or wain; a
  ::  Hoon file must be a property or suite.
  ^-  tang
  =/  policy  (file-policy:web ~[%md])
  =/  found
    |=  [=policy:ufiles rel=path]
    ^-  (unit codec:ufiles)
    (file-codec:ufiles policy rel |)
  ;:  weld
    (expect-eq !>(`%cord) !>((found policy /clay/quiz/now/data/p/hoon)))
    (expect-eq !>(`%text) !>((found policy /clay/quiz/now/data/n/md)))
    (expect-eq !>(~) !>((found policy /clay/quiz/now/data/n/txt)))
    (expect-eq !>(~) !>((found (file-policy:web ~) /clay/quiz/now/a/md)))
    (expect-eq !>(`unindexed:qfiles) !>((admits:ufiles policy /a/hoon 'x')))
    (expect-eq !>(~) !>((admits:ufiles policy /a/md 'x')))
  ==
::
++  test-submit-ack-and-error
  ^-  tang
  =/  started  (api '{"op":"cancel","id":"3"}')
  =/  a  +.started
  =/  success  (on-agent.a /quiz-http/request [%poke-ack ~])
  =/  failure
    (on-agent.a /quiz-http/request [%poke-ack `~[[%leaf "no"]]])
  ;:  weld
    (expect-eq !>(2) !>((lent -.started)))
    (expect-eq !>(202) !>((status -.success)))
    (expect-eq !>(422) !>((status -.failure)))
    (expect-eq !>(~) !>(api.state:+.success))
    (expect-eq !>('{"accepted":true}') !>((response-body -.success)))
  ==
::
++  test-delete-and-clear
  ::  Both poke %quiz; a named refusal becomes 404 or 409.
  ^-  tang
  =/  delete  (api '{"op":"delete","id":"3"}')
  =/  clear  (api '{"op":"clear"}')
  =/  a  +.delete
  =/  nack
    |=  code=tape
    ^-  @ud
    =/  got  (on-agent.a /quiz-http/request [%poke-ack `~[leaf+code]])
    (status -.got)
  =/  pokes
    |=  cards=(list card:agent:gall)
    ^-  (list action:app)
    %+  murn  cards
    |=  c=card:agent:gall
    ^-  (unit action:app)
    ?.  ?=([%pass * %agent * %poke %quiz-action *] c)  ~
    `!<(action:app q.cage.task.q.c)
  ;:  weld
    (expect-eq !>(~[[%delete 3]]) !>((pokes -.delete)))
    (expect-eq !>(~[[%clear ~]]) !>((pokes -.clear)))
    (expect-eq !>(404) !>((nack "run-not-found")))
    (expect-eq !>(409) !>((nack "run-unfinished")))
    (expect-eq !>(422) !>((nack "other")))
    %+  expect-eq  !>(202)
    !>((status -:(on-agent.+.clear /quiz-http/request [%poke-ack ~])))
  ==
::
++  test-busy-timeout-and-stale-reply
  ^-  tang
  =/  started  (api '{"op":"cancel","id":"3"}')
  =/  a  +.started
  =/  req
    %:  request  %'POST'  '/apps/quiz/api'
      `(as-octs:mimes:html '{"op":"cancel","id":"4"}')
    ==
  =/  busy  (on-poke.a %handle-http-request !>(['other' req]))
  =/  late  (on-agent.a /quiz-http/other [%poke-ack ~])
  =/  timeout  (on-arvo.a /quiz-http/request [%behn %wake ~])
  =/  finished  +.timeout
  =/  stale  (on-agent.finished /quiz-http/request [%poke-ack ~])
  ;:  weld
    (expect-eq !>(503) !>((status -.busy)))
    (expect-eq !>(~) !>(-.late))
    (expect-eq !>(504) !>((status -.timeout)))
    (expect-eq !>(~) !>(api.state:+.timeout))
    (expect-eq !>(~) !>(-.stale))
  ==
::
++  test-patch-round-trip
  ^-  tang
  =/  base  defaults:engine
  =/  cfg  base(size-start 3, size-max 40, duplicates %exact, on-timeout %fail)
  =/  out  (config-out:codec cfg)
  ?>  ?=([%o *] out)
  =/  whole  (patch-in:codec out)
  =/  one  (pairs:enjs:format ~[['requested' n+'7'] ['size-max' ~]])
  =/  some  (patch-in:codec one)
  =/  bad  [%o (~(put by p.out) 'duplicates' s+'never')]
  ;:  weld
    (expect-eq !>(cfg) !>((merge:job base whole)))
    (expect-eq !>(base(requested 7)) !>((merge:job base some)))
    (expect-eq !>(some) !>((patch-in:codec (patch-out:codec some))))
    (expect-eq !>(s+'exact') !>((~(got by p.out) 'duplicates')))
    (expect !>(=(~ (mole |.((patch-in:codec bad))))))
  ==
::
++  test-decimal-precision
  ^-  tang
  =/  n  9.007.199.254.740.993
  =/  encoded  (decimal:codec n)
  ;:  weld
    (expect-eq !>(s+'9007199254740993') !>(encoded))
    (expect-eq !>(n) !>((natural:codec encoded)))
  ==
::
++  test-json-escape-round-trip
  ^-  tang
  =/  raw=@t  (crip "<script>\"&\0a</script>")
  =/  encoded  (sample-out:codec [42 raw])
  =/  decoded  (need (de:json:html (en:json:html encoded)))
  (expect-eq !>(encoded) !>(decoded))
::
++  test-page-text-escaped
  ^-  tang
  =/  spec  spec:web
  =/  tag  ;p:"<script>alert(1)</script>"
  =.  brand.spec  ~[tag]
  =/  html  (crip (en-xml:html (build:shell:web spec)))
  (expect !>(?=(^ (find "&lt;script&gt;" (trip html)))))
::
++  test-private-response-excludes-foreign-watchers
  ^-  tang
  =/  bowl  bol
  =.  sup.bowl
    %-  malt
    :~  [~[/foreign] [~nec /http-response/request]]
        [~[/local] [~zod /http-response/request]]
        [~[/unrelated] [~bud /http-response/other]]
    ==
  =/  a  ~(. agent bowl)
  =/  req  (request %'POST' '/apps/quiz/api' `[2 '{}'])
  =/  got  (on-poke.a %handle-http-request !>(['request' req]))
  ?>  ?=(^ -.got)
  =/  first  i.-.got
  =/  expected=card:agent:gall
    [%give %kick ~[/http-response/request] `~nec]
  (expect-eq !>(expected) !>(first))
::
++  test-suite-reply-timeout-and-stale-wire
  ^-  tang
  =/  a  ~(. agent bol)
  =/  doc=document:suite:codec
    [[~zod %quiz 1] /tests/example/hoon '' ~]
  =.  a  a(api.state `['request' ~2026.10.15 [%suite doc]])
  =/  bad  (on-arvo.a /quiz-http/request [%clay %writ ~])
  =/  late  (on-arvo.a /quiz-http/other [%clay %writ ~])
  =/  timeout  (on-arvo.a /quiz-http/request [%behn %wake ~])
  ;:  weld
    (expect-eq !>(422) !>((status -.bad)))
    (expect-eq !>(~) !>(api.state:+.bad))
    (expect-eq !>(~) !>(-.late))
    (expect-eq !>(504) !>((status -.timeout)))
    (expect-eq !>(4) !>((lent -.timeout)))
  ==
::
++  test-file-wire-timeout-and-reload
  ^-  tang
  =/  a  ~(. agent bol)
  =/  held=pending:ufiles:web
    ['request' 'change' %save /example/hoon `'text' ~2026.10.15]
  =.  a  a(files.state `held)
  =/  got  (on-arvo.a /urui-files/change/timeout [%behn %wake ~])
  =/  loaded  (on-load.a on-save.a)
  ;:  weld
    (expect-eq !>(504) !>((status -.got)))
    (expect-eq !>(~) !>(files.state:+.got))
    (expect-eq !>(~) !>(files.state:+.loaded))
  ==
::
++  test-workbench-clay-only
  ::  Paths outside /clay are refused, as is a save of untracked Markdown.
  ^-  tang
  =/  cases
    :~  ['{"op":"save","path":["work","copy","hoon"],"text":"x"}' 400]
        ['{"op":"save","path":["examples","copy","hoon"],"text":"x"}' 400]
        ['{"op":"delete","path":["docs","source-format","md"]}' 400]
        ['{"op":"save","path":["clay","quiz","now","x","md"],"text":"x"}' 400]
    ==
  %-  zing
  %+  turn  cases
  |=  [body=@t expected=@ud]
  =/  req  (request %'POST' '/apps/quiz/files' `(as-octs:mimes:html body))
  =/  response  (poke req)
  (expect-eq !>(expected) !>((status -.response)))
::
++  test-correlated-run-reply
  ^-  tang
  =/  a  ~(. agent bol)
  =.  a  a(api.state `['ticket' ~2026.10.15 [%run ~]])
  =/  ack  (on-agent.a /quiz-http/ticket [%poke-ack ~])
  =/  wrong  (on-poke.a %quiz-admitted !>(['other' 6]))
  =/  got  (on-poke.a %quiz-admitted !>(['ticket' 9.007.199.254.740.993]))
  =/  done  +.got
  =/  stale  (on-agent.done /quiz-http/ticket [%poke-ack ~])
  ;:  weld
    (expect-eq !>(~) !>(-.ack))
    (expect-eq !>(api.state.a) !>(api.state:+.ack))
    (expect-eq !>(~) !>(-.wrong))
    (expect-eq !>(202) !>((status -.got)))
    (expect-eq !>(~) !>(api.state.done))
    (expect-eq !>(~) !>(-.stale))
    %+  expect-eq
      !>('{"id":"9007199254740993","accepted":true}')
    !>((response-body -.got))
  ==
::
++  test-correlated-run-rejection
  ^-  tang
  =/  a  ~(. agent bol)
  =.  a  a(api.state `['ticket' ~2026.10.15 [%run ~]])
  =/  got  (on-agent.a /quiz-http/ticket [%poke-ack `~[[%leaf "no"]]])
  (expect-eq !>(422) !>((status -.got)))
::
++  test-inspection-response
  ^-  tang
  =/  parts=parts:engine  [!>(|=(n=@ud &)) ~ ~ ~ %pass]
  =/  got=result:build
    [%ready [~zod %quiz 1] [`0v123 defaults:engine] parts ~]
  =/  cards  (conf-response:agent 'ticket' got)
  =/  body  (object:codec (need (de:json:html (response-body cards))))
  ;:  weld
    (expect-eq !>(200) !>((status cards)))
    (expect-eq !>(s+'0v123') !>((field:codec body 'seed')))
    %+  expect-eq
      !>((config-out:codec defaults:engine))
    !>((field:codec body 'config'))
  ==
::
++  test-inspection-timeout-reply-and-reload
  ^-  tang
  =/  made
    (prepare:build [~zod %quiz 1] /draft/hoon '|%  ++  fate  |=(@ud &)  --')
  ?>  ?=(%.y -.made)
  =/  a  ~(. agent bol)
  =.  a
    a(api.state `['request' ~2026.10.15 [%conf p.made & ~ ~]])
  =/  bad  (on-arvo.a /quiz-http/request [%clay %writ ~])
  =/  late  (on-arvo.a /quiz-http/other [%clay %writ ~])
  =/  timeout  (on-arvo.a /quiz-http/request [%behn %wake ~])
  =/  loaded  (on-load.a on-save.a)
  ;:  weld
    (expect-eq !>(422) !>((status -.bad)))
    (expect-eq !>(~) !>(api.state:+.bad))
    (expect-eq !>(~) !>(-.late))
    (expect-eq !>(504) !>((status -.timeout)))
    (expect-eq !>(4) !>((lent -.timeout)))
    (expect-eq !>(~) !>(api.state:+.loaded))
  ==
::
++  test-admitted-foreign-denied
  ^-  tang
  =/  bowl  bol
  %-  expect-fail
  |.  (on-poke:~(. agent bowl(src ~nec)) %quiz-admitted !>(['x' 1]))
::
++  test-set-timeouts-pokes-engine
  ^-  tang
  =/  body
    '{"op":"set-timeouts","call-time":5,"build-time":30,"arm-time":60}'
  =/  started  (api body)
  =/  sent  (snag 0 -.started)
  ?>  ?=([%pass * %agent [@ %quiz] %poke *] sent)
  =/  wanted=action:app  [%timeouts ~s5 ~s30 ~m1]
  =/  done  (on-agent:+.started /quiz-http/request [%poke-ack ~])
  =/  bad
    %-  api
    '{"op":"set-timeouts","call-time":0,"build-time":30,"arm-time":60}'
  ;:  weld
    (expect-eq !>(%quiz-action) !>(p.cage.task.q.sent))
    (expect !>(=(q.q.cage.task.q.sent wanted)))
    (expect-eq !>(202) !>((status -.done)))
    (expect-eq !>(400) !>((status -.bad)))
  ==
::
++  test-spec-hosts-limits-in-settings
  ::  urui splices this marl into its Settings dialog; urui tests that.
  ::  The limits come first, then the tracked marks at the end.
  ^-  tang
  =/  extra=marl  settings:spec:web
  =/  id-of
    |=  node=manx
    ^-  tape
    (zing (turn a.g.node |=([n=mane v=tape] ?:(=(%id n) v ~))))
  =/  ids=(list tape)  (turn c:(snag 0 extra) id-of)
  =/  boxes=(list tape)
    %+  turn  c:(snag 1 extra)
    |=(kid=manx (zing (turn c.kid id-of)))
  ;:  weld
    (expect-eq !>(2) !>((lent extra)))
    (expect-eq !>("quiz-limits") !>((id-of (snag 0 extra))))
    (expect-eq !>("quiz-tracked") !>((id-of (snag 1 extra))))
    (expect !>(?=(~ (find ~["quiz-limits-save"] ids))))
    (expect !>(?=(^ (find ~["quiz-track-txt"] boxes))))
    (expect !>(?=(^ (find ~["quiz-track-md"] boxes))))
  ==
::
++  test-limits-follow-engine-subscription
  ^-  tang
  =/  a  ~(. agent bol)
  =/  init  on-init.a
  =/  watch=card:agent:gall
    [%pass /quiz-timeouts %agent [~zod %quiz] %watch /timeouts]
  =/  update=update:app  [%timeouts ~s7 ~s40 ~m3]
  =/  fact  (on-agent.a /quiz-timeouts [%fact %quiz-update !>(update)])
  =/  b  +.fact
  =/  body  (as-octs:mimes:html '{"op":"timeouts"}')
  =/  req  (request %'POST' '/apps/quiz/api' `body)
  =/  read  (on-poke:b %handle-http-request !>(['request' req]))
  =/  got  (de:json:html (response-body -.read))
  =/  kick  (on-agent.a /quiz-timeouts [%kick ~])
  ;:  weld
    (expect !>(?=(^ (find ~[watch] -.init))))
    (expect-eq !>(default-timeouts:job) !>(limits.state.a))
    (expect-eq !>([~s7 ~s40 ~m3]) !>(limits.state.b))
    (expect-eq !>(~[watch]) !>(-.kick))
    %+  expect-eq  !>(`(timeouts-out:codec [~s7 ~s40 ~m3]))
    !>(got)
  ==
::
++  test-tracked-follows-engine-subscription
  ::  Tracked marks come from %quiz's /tracked facts, never a scry.
  ^-  tang
  =/  a  ~(. agent bol)
  =/  init  on-init.a
  =/  watch=card:agent:gall
    [%pass /quiz-tracked %agent [~zod %quiz] %watch /tracked]
  =/  marks=tracked:app  (silt `(list ?(%txt %md))`~[%md])
  =/  update=update:app  [%tracked marks]
  =/  fact  (on-agent.a /quiz-tracked [%fact %quiz-update !>(update)])
  =/  b  +.fact
  =/  body  (as-octs:mimes:html '{"op":"tracked"}')
  =/  req  (request %'POST' '/apps/quiz/api' `body)
  =/  read  (on-poke:b %handle-http-request !>(['request' req]))
  =/  got  (de:json:html (response-body -.read))
  =/  kick  (on-agent.a /quiz-tracked [%kick ~])
  ;:  weld
    (expect !>(?=(^ (find ~[watch] -.init))))
    (expect-eq !>(`tracked:app`~) !>(tracked.state.a))
    (expect-eq !>(marks) !>(tracked.state.b))
    (expect-eq !>(~[watch]) !>(-.kick))
    (expect-eq !>(`(tracked-out:codec marks)) !>(got))
  ==
--
