clearscreen.
set n to time:seconds - missionTime.
set tpl to time:seconds - n.
deploy().
run DragonAfterDeploy.

function deploy {
    set t to "N/A".
    set timetodeploy to 30.
    set c to 0.
    set missionstatus to "Getting ready for Dragon separation, T+: " + round(tpl,1) + " Seconds".
    lock steering to srfprograde.
    printing().
    until vang(ship:facing:vector, ship:velocity:surface)<0.25 {
      printing().
    }

    set c to time:seconds + timetodeploy.
    until time:seconds > c {
      clearscreen.
      printing().
    }

    set missionstatus to "Dragon deploy, T+: " + round(tpl,1) + " Seconds".
    print missionstatus.
    stage.
}


function printing {
  clearscreen.
  set tpl to time:seconds - n.
  if c > 0 {
    set ti to c - time:seconds.
  } else {
    set ti to timetodeploy.
  }

  print "Mission status: " + missionstatus.
  print "Left to payload deploy: " + round(ti,1) + " Seconds".
  print "T: " + round(abs(tpl),1) + " Seconds".
  print "Press 10 to abort current program".
}