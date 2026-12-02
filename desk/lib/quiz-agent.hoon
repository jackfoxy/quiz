/-  app=quiz-app
/+  default-agent, job=quiz-job, engine=quiz-engine
/+  build=quiz-build, suite=quiz-suite, replay=quiz-replay
::  Gall adapter: pinned Clay builds and publication around the pure job core.
::
=+  state=initial:job
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %.n) bowl)
    ops
      |%
      ::
      ++  parse-id
        ::  A canonical, nonzero @ud run id from a path segment.
        |=  text=@ta
        ^-  (unit run-id:app)
        =/  parsed  (slaw %ud text)
        ?~  parsed  ~
        ?.  &((gth u.parsed 0) =(text (scot %ud u.parsed)))  ~
        parsed
      ::
      ++  begin
        ::  Pin once at activation; all source/import reads share this revision.
        |=  [s=state:job id=run-id:app]
        ^-  (quip card:agent:gall state:job)
        =/  rec  (~(got by records.saved.s) id)
        =/  req  request.rec
        =/  pinned  (pin:build our.bowl desk.req revision.req now.bowl)
        ?:  ?=(%.n -.pinned)
          [~ (finish:job s id [%invalid p.pinned] now.bowl)]
        =/  source  source.req
        =/  read
          ?-  -.source
            %draft
              =/  saved  replay.rec
              =/  path  ?~(saved /draft/hoon path.u.saved)
              (prepare:suite p.pinned path text.source ~)
            %file  (prepare-file:suite p.pinned path.source ~)
            %suite  (prepare-file:suite p.pinned path.source arms.source)
          ==
        ?:  ?=(%.n -.read)
          [~ (finish:job s id [%invalid p.read] now.bowl)]
        =/  raw  p.read
        =.  rec
          rec(snapshot `[where.raw path.raw source.raw (shax source.raw)])
        =.  s  s(records.saved (~(put by records.saved.s) id rec))
        ?:  ?=(%suite -.source)
          (send-build s(active `[id [%suite-build raw]]) (request:suite raw))
        =/  prepared
          =/  saved  replay.rec
          ?^  saved  (resolve:replay our.bowl now.bowl u.saved)
          (prepare:build where.raw path.raw source.raw)
        ?:  ?=(%.n -.prepared)
          [~ (finish:job s id [%invalid p.prepared] now.bowl)]
        =/  doc  p.prepared
        ?:  ?=(%file -.source)
          (send-build s(active `[id [%file doc]]) (saved-request:build doc))
        =/  requests  (draft-requests:build doc)
        ?~  requests
          =/  limit  build.timeouts.saved.s
          (property-ready s id doc ~>(%jinx.limit (draft:build doc ~)))
        (send-build s(active `[id [%draft doc t.requests ~]]) i.requests)
      ::
      ++  send-build
        ::  One Clay %warp, under a fresh token so a stale reply is ignored.
        |=  [s=state:job request=[ship desk (unit rave:clay)]]
        ^-  (quip card:agent:gall state:job)
        =/  token  next-token.saved.s
        :_  s(next-token.saved +(token), build-token `token)
        ~[[%pass /quiz/build/(scot %ud token) %arvo %c %warp request]]
      ::
      ++  property-ready
        ::  Start a built property. The request's seed and conf override the
        ::  document's; replay inputs are captured before the first step.
        |=  [s=state:job id=run-id:app doc=prepared:build built=result:build]
        ^-  (quip card:agent:gall state:job)
        ?:  ?=(%invalid -.built)
          [~ (finish:job s id built now.bowl)]
        =/  rec  (~(got by records.saved.s) id)
        ::  A replay keeps its recorded conf; a patch edits the document's.
        =/  base  config.settings.built
        =/  changes  config.request.rec
        =/  cfg=conf:engine
          ?^  replay.rec  config.u.replay.rec
          ?~(changes base (merge:job base u.changes))
        ?.  (valid-config:build cfg)
          =/  bad  (issue:build %conf-range path.doc [1 1] `%conf ~)
          [~ (finish:job s id [%invalid bad] now.bowl)]
        =/  override-seed  seed.request.rec
        =/  seed
          ?^  override-seed  u.override-seed
          =/  doc-seed  seed.settings.built
          ?~(doc-seed (need seed.rec) u.doc-seed)
        =/  captured  (capture:replay doc seed cfg)
        ?:  ?=(%.n -.captured)
          [~ (finish:job s id [%invalid p.captured] now.bowl)]
        =.  rec
          %=  rec
            replay  `p.captured
            seed  `seed
            config  `cfg
            status  %running
            updated  now.bowl
          ==
        =/  run  (init:engine seed cfg parts.built)
        =.  within.run  within.built
        =/  =mode:app  mode.request.rec
        =?  run  ?=(%preview -.mode)
          (previewing:engine run count.mode verdicts.mode alts.mode)
        =?  run  ?=(%examples -.mode)  (searching:engine run count.mode)
        :-  ~
        %=  s
          active  `[id [%property run]]
          records.saved  (~(put by records.saved.s) id rec)
        ==
      ::
      ++  publish
        ::  Notify both subscriptions of changes, then schedule one wake.
        |=  [old=state-0:app next=state:job cards=(list card:agent:gall)]
        ^-  (quip card:agent:gall _this)
        =/  changes=(list card:agent:gall)
          %+  roll  ~(tap by records.saved.next)
          |=  [[id=run-id:app rec=record:app] out=(list card:agent:gall)]
          =/  was  (~(get by records.old) id)
          ?:  =(was `rec)  out
          :_  out
          :*  %give  %fact  ~[/runs /run/(scot %ud id)]
              %quiz-update  !>(`update:app`[%run rec])
          ==
        =.  cards  (weld changes cards)
        =/  removed=(list card:agent:gall)
          %+  roll  order.old
          |=  [id=run-id:app out=(list card:agent:gall)]
          ?:  (~(has by records.saved.next) id)  out
          =/  fact=card:agent:gall
            :*  %give  %fact  ~[/runs /run/(scot %ud id)]
                %quiz-update  !>(`update:app`[%deleted id])
            ==
          [fact [%give %kick ~[/run/(scot %ud id)] ~] out]
        =.  cards  (weld cards removed)
        =?  cards  !=(timeouts.old timeouts.saved.next)
          :_  cards
          :*  %give  %fact  ~[/timeouts]  %quiz-update
              !>(`update:app`[%timeouts timeouts.saved.next])
          ==
        =?  cards  !=(tracked.old tracked.saved.next)
          :_  cards
          :*  %give  %fact  ~[/tracked]  %quiz-update
              !>(`update:app`[%tracked tracked.saved.next])
          ==
        =?  cards  !=(order.old order.saved.next)
          :_  cards
          :*  %give  %fact  ~[/runs]  %quiz-update
              !>(`update:app`[%runs order.saved.next])
          ==
        =/  active  active.next
        =/  needs-wake
          ?:  !=(~ aborted.next)  &
          ?~  active  !=(~ queue.saved.next)
          =/  rec  (~(got by records.saved.next) id.u.active)
          |(=(%cancelling status.rec) =(~ build-token.next))
        ?:  |(!needs-wake !=(~ timer.next))  [cards this(state next)]
        =/  token  next-token.saved.next
        =/  when  (add now.bowl (div ~s1 100))
        :_  this(state next(next-token.saved +(token), timer `[token when]))
        (snoc cards [%pass /quiz/tick/(scot %ud token) %arvo %b %wait when])
      --
::
++  on-init  `this
::
++  on-save
  ::  Only durable state: jobs, timers and pending builds are transient.
  ^-  vase
  !>([%0 saved.state])
::
++  on-load
  ::  Unfinished runs are cancelled with %reload; finished ones are kept.
  |=  old=vase
  ^-  (quip card:agent:gall _this)
  =/  loaded  !<(versioned-state:app old)
  (publish:ops +.loaded (restore:job +.loaded now.bowl) ~)
::
++  on-poke
  ::  Local only. %quiz-submit admits a request and returns its id to
  ::  %quiz-web; %quiz-action runs, cancels, deletes, clears, or sets
  ::  timeouts or tracked marks.
  |=  [=mark =vase]
  ^-  (quip card:agent:gall _this)
  ?>  =(our.bowl src.bowl)
  ?:  =(%quiz-submit mark)
    =/  [ticket=@ta req=request:app]  !<([@ta request:app] vase)
    =/  id  next-id.saved.state
    =/  admitted  (admit:job state req now.bowl eny.bowl)
    ~|  ?:(?=(%.n -.admitted) p.admitted %admit)
    ?>  ?=(%.y -.admitted)
    =/  response=card:agent:gall
      :*  %pass  /quiz-admitted  %agent  [our.bowl %quiz-web]
          %poke  %quiz-admitted  !>([ticket id])
      ==
    (publish:ops saved.state p.admitted ~[response])
  ?>  =(%quiz-action mark)
  =/  command  !<(action:app vase)
  =/  next=state:job
    ?-  -.command
      %run
        =/  admitted  (admit:job state +.command now.bowl eny.bowl)
        ~|  ?:(?=(%.n -.admitted) p.admitted %admit)
        ?>  ?=(%.y -.admitted)
        p.admitted
      %cancel  (cancel:job state id.command now.bowl)
      %delete
        ::  Refused by name, so %quiz-web can tell missing from unfinished.
        =/  rec  (~(get by records.saved.state) id.command)
        ?~  rec  ~|(%run-not-found !!)
        ?.  =(%done status.u.rec)  ~|(%run-unfinished !!)
        (delete:job state id.command)
      %clear
        =/  ids  order.saved.state
        =/  s  state
        |-  ^-  state:job
        ?~  ids  s
        $(ids t.ids, s (delete:job s i.ids))
      %timeouts
        ~|  %bad-timeouts
        ?>  (valid-timeouts:job +.command)
        state(timeouts.saved +.command)
      %track  state(tracked.saved tracked.command)
    ==
  (publish:ops saved.state next ~)
::
++  on-watch
  ::  Local only. /runs and /timeouts give the current value; /run/<id>
  ::  gives one record.
  |=  =path
  ^-  (quip card:agent:gall _this)
  ?>  =(our.bowl src.bowl)
  ?:  =(/runs path)
    :_  this
    ~[[%give %fact ~ %quiz-update !>(`update:app`[%runs order.saved.state])]]
  ?:  =(/timeouts path)
    =/  limits  timeouts.saved.state
    :_  this
    ~[[%give %fact ~ %quiz-update !>(`update:app`[%timeouts limits])]]
  ?:  =(/tracked path)
    =/  marks  tracked.saved.state
    :_  this
    ~[[%give %fact ~ %quiz-update !>(`update:app`[%tracked marks])]]
  ?>  ?=([%run @ ~] path)
  =/  id  (parse-id:ops i.t.path)
  ?>  ?=(^ id)
  =/  rec  (~(get by records.saved.state) u.id)
  ?>  ?=(^ rec)
  :_  this
  ~[[%give %fact ~ %quiz-update !>(`update:app`[%run u.rec])]]
::
++  on-peek
  ::  /x/runs, /x/summaries, /x/limits, /x/version, /x/timeouts,
  ::  /x/tracked and /x/run/<id>. Summaries follow `order`, newest first.
  |=  =path
  ^-  (unit (unit cage))
  ?:  =(/x/runs path)  ``noun+!>(order.saved.state)
  ?:  =(/x/summaries path)
    =/  rows=(list summary:app)
      %+  turn  order.saved.state
      |=(id=run-id:app (summarize:job (~(got by records.saved.state) id)))
    ``noun+!>(rows)
  ?:  =(/x/limits path)  ``noun+!>(defaults:engine)
  ?:  =(/x/version path)  ``noun+!>(version:engine)
  ?:  =(/x/timeouts path)  ``noun+!>(timeouts.saved.state)
  ?:  =(/x/tracked path)  ``noun+!>(tracked.saved.state)
  ?.  ?=([%x %run @ ~] path)  ~
  =/  id  (parse-id:ops i.t.t.path)
  ?~  id  ~
  =/  rec  (~(get by records.saved.state) u.id)
  ?~  rec  [~ ~]
  ``noun+!>(u.rec)
::
++  on-leave  on-leave:def
::
++  on-agent
  ::  Admission poke acks from %quiz-web need no handling.
  |=  [=wire =sign:agent:gall]
  ^-  (quip card:agent:gall _this)
  `this
::
++  on-arvo
  ::  A tick wake does one kind of work or, as an error wake, interrupts
  ::  the job the aborted tick ran. A build reply continues that job's build.
  |=  [=wire =sign-arvo]
  ^-  (quip card:agent:gall _this)
  ?:  ?=([%quiz %tick @ ~] wire)
    =/  timer  timer.state
    ?~  timer  `this
    ?.  =((scot %ud token.u.timer) i.t.t.wire)  `this
    ?.  ?=([%behn %wake *] sign-arvo)  `this
    =/  next=state:job  state(timer ~)
    ::  An error wake means the runtime aborted this tick's previous event.
    ::  Vere replays that event as a %crud with its own `now`, so how long
    ::  it ran is unknown here. Note when the tick was due and judge on the
    ::  next wake, whose `now` is fresh; an unjudged abort keeps its time.
    ?^  +>.sign-arvo
      =/  began  (fall aborted.next when.u.timer)
      (publish:ops saved.state next(aborted `began) ~)
    ::  The wake after an abort judges it. The span from the aborted tick's
    ::  due time is at least that event's run time.
    =/  held  aborted.next
    ?^  held
      =/  spent  (sub now.bowl (min now.bowl u.held))
      =.  next  next(aborted ~)
      (publish:ops saved.state (interrupt:job next now.bowl spent) ~)
    ::  One kind of work per tick, so an aborted tick has one culprit:
    ::  a slice of the active job, or the start of the next queued job.
    =/  working  active.next
    ?:  ?&(?=(^ working) !?=(%waiting -.work.u.working))
      =.  next  (adapt:job next now.bowl)
      (publish:ops saved.state (advance:job next now.bowl) ~)
    =.  next  (activate:job next now.bowl)
    =/  current  active.next
    ?:  ?&(?=(^ current) ?=(%waiting -.work.u.current))
      =/  started  (begin:ops next id.u.current)
      (publish:ops saved.state +.started -.started)
    (publish:ops saved.state next ~)
  ?.  ?=([%quiz %build @ ~] wire)  `this
  =/  token  build-token.state
  ?~  token  `this
  ?.  =((scot %ud u.token) i.t.t.wire)  `this
  ?.  ?=([%clay %writ *] sign-arvo)  `this
  =/  current  active.state
  ?~  current  `this
  =/  rec  (~(got by records.saved.state) id.u.current)
  ?:  =(%cancelling status.rec)  `this
  =/  next=state:job  state(build-token ~)
  =/  work  work.u.current
  =/  taken=(quip card:agent:gall state:job)
    ?+  -.work  [~ next]
      %file
        =/  limit  build.timeouts.saved.next
        =/  built
          ~>  %jinx.limit
          (take-saved:build doc.work p.sign-arvo)
        (property-ready:ops next id.rec doc.work built)
      %suite-build
        =/  built  (take-built:suite doc.work p.sign-arvo)
        ?:  ?=(%invalid -.built)
          [~ (finish:job next id.rec built now.bowl)]
        =.  rec
          %=  rec
            status  %running
            updated  now.bowl
            counts  [%suite counts.built %unavailable]
          ==
        :-  ~
        %=  next
          active  `[id.rec [%suite +.built]]
          records.saved  (~(put by records.saved.next) id.rec rec)
        ==
      %draft
        =/  replies  [p.sign-arvo replies.work]
        =/  todo  requests.work
        ?^  todo
          =.  next
            next(active `[id.rec work(requests t.todo, replies replies)])
          (send-build:ops next i.todo)
        =/  limit  build.timeouts.saved.next
        =/  built
          ~>  %jinx.limit
          (draft:build doc.work (flop replies))
        (property-ready:ops next id.rec doc.work built)
    ==
  (publish:ops saved.state +.taken -.taken)
::
++  on-fail  on-fail:def
--
