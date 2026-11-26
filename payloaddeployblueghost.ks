clearscreen.
set missionstatus to "Awaiting for payload separation".
set n to time:seconds-missiontime.
set tpl to time:seconds - n.
set c to 0.
printing().
deploy().


function deploy {
    set t to "N/A".
    set timetodeploy to 140.
    set numberofdeploys to 2.
    set c to timetodeploy+time:seconds.
    set missionstatus to "Getting ready for payload separation, T+: " + round(tpl,1) + " Seconds".
    wait 0.1.
    set steeringManager:maxstoppingtime to 0.05.
    lock steering to srfretrograde.
    until numberofdeploys = 0 {
      if numberofdeploys = 2 { set timetodeploy to 140. }
      if numberofdeploys = 1 { set timetodeploy to 140. }
      set c to time:seconds + timetodeploy.
      until time:seconds > c {
        printing().
      }

      stage.
      set ship:control:fore to -1.
      wait 0.5.
      set ship:control:fore to 0.
      set numberofdeploys to numberofdeploys - 1.
      set missionstatus to "Payload deploy, number left: " + numberofdeploys +" T+: " + round(tpl,1) + " Seconds".
      print missionstatus.
    }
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