/+  *test, markdown=quiz-markdown
|%
::
++  has
  ::  Whether `text` contains `part`.
  |=  [text=@t part=tape]
  ^-  ?
  ?=(^ (find part (trip text)))
::
++  test-renders-markdown
  ^-  tang
  =/  html  (need (render:markdown '# Title\0a\0aSome *em* text.'))
  ;:  weld
    (expect !>((has html "<h1")))
    (expect !>((has html "<em>em</em>")))
  ==
::
++  test-keeps-safe-links-only
  ::  http(s), mailto and relative links stay; other schemes go.
  ^-  tang
  =/  html
    %-  need
    %-  render:markdown
    '[a](https://example.com) [b](javascript:alert(1)) [c](notes.md)'
  ;:  weld
    (expect !>((has html "href=\"https://example.com\"")))
    (expect !>((has html "href=\"notes.md\"")))
    (expect !>(!(has html "javascript")))
  ==
::
++  test-drops-unknown-tags
  ^-  tang
  =/  html  (need (render:markdown '<script>alert(1)</script>\0a\0atext'))
  (expect !>(!(has html "<script")))
::
++  test-refuses-over-limit
  ^-  tang
  =/  big  (fil 3 +(limit:markdown) 'a')
  (expect-eq !>(~) !>((render:markdown big)))
--
