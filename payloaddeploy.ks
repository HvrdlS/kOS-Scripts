clearscreen.
parameter numdeploys, deployinterval.
set missionstatus to "Awaiting for payload separation".
set n to time:seconds - missiontime.
set tpl to time:seconds - n.
set c to 0.
printing().
deploy(numdeploys, deployinterval).


function deploy {
  parameter numdeploys, deployinterval.

  set missionstatus to "Getting ready for payload separation, T+: " + round(tpl,1) + " Seconds".
  set steeringManager:maxstoppingtime to 0.08.
  lock steering to srfprograde.

  until vang(ship:facing:vector, ship:velocity:surface)<0.5 {
      printing().
  }

  set ti1 to time:seconds + 4.
  until time:seconds > ti1 {
      printing().
  }

  unlock steering.

  set ship:control:starboard to 1.
  wait 1.
  set ship:control:starboard to 0.

  for i in range(1, numdeploys+1) {
    set c to time:seconds + deployinterval.
    set missionstatus to "Next payload deployment: " + i + "/" + numdeploys.

    until time:seconds > c {
      printing().
    }

    stage.

    set ship:control:fore to -1.
    wait 0.5.
    set ship:control:fore to 0.

    set missionstatus to "Payload deployed: " + i + "/" + numdeploys + " T+: " + round(tpl,1) + " Seconds".
    printing().
  }

  set missionstatus to "All payloads deployed".
  set c to time:seconds.
  printing().
}


function abortofscript {
    clearscreen.
    print "Program aborted".
    shutdown.
}


function printing {
    clearscreen.
    set tpl to time:seconds - n.
    print "Mission status: " + missionstatus.
    print "Left to payload deploy: " + round(c-time:seconds,1) + " Seconds".
    print "T: " + round(abs(tpl),1) + " Seconds".
    print "Press 10 to abort current program".
}