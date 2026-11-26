@CLOBBERBUILTINS on.
//Settings
clearscreen.
set TargetAp to 180000.
set TargetPe to 140000.
set Azimuth to 90.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set startsteer to lookDirUp(up:forevector, ship:facing:topvector).
set PitchKickAlt to 180.
set sec to 35.
set min to 31.
set hour to 1.
set clock to "01:31:35".
set rm to 1.
lights off.
print "Running hardware...".
wait 5.
set n to time:seconds + ((hour-time:hour)*60+min-time:minute)*60+(sec-time:second).
lock t to (n - time:seconds)+10.
lock rclock to time:clock.
until rclock >= clock and rclock <= clock {
  clearscreen.
  print "Left: " + t + " Seconds".
  wait 0.1.
}

set done to False.
until false {
  //Liftoff
  print "Ready for launch".
  wait 0.
  lock steering to startsteer.
  sas off.
  print "T-10".
  wait 1.
  print "T-9".
  wait 1.
  print "T-8".
  wait 1.
  print "T-7".
  wait 1.
  print "T-6".
  stage.
  print "Water Deluge System Activated!".
  wait 1.
  print "T-5".
  wait 1.
  print "T-4".
  wait 1.
  print "T-3".
  stage.
  lock throttle to 0.01.
  wait 1.
  print "T-2".
  set now to time:seconds.
  lock t to time:seconds - now.
  lock throttle to min(1, t/1).
  print "Ignition!".
  wait 1.
  print "T-1".
  wait 1.
  print "T-0".
  stage.
  print "Liftoff!".
  set engList to ship:partstagged("BE").
  set engList1 to ship:partstagged("CE").
  set rm to 2.
  wait 0.

  //Ascent
  wait 0.
  if rm = 2 {
    wait until ship:altitude > PitchKickAlt - 100.
    print "Falcon 9 is cleared the towers...".  
    lock steering to heading(Azimuth, 90).
    
    wait until ship:altitude > PitchKickAlt.
    lock steering to heading(Azimuth, 90-(((ship:apoapsis/TargetPe)^0.7)*100)).
    print "Gravity Turn".

    wait until ship:altitude > 2200.
    lock throttle to 1.61*twr.
    for eng in engList { set eng:thrustlimit to 80. }
    print "Throttle down all engines".

    set oldq to ship:q.
    wait 0.1.
    set newq to ship:q.
    until newq < oldq {
      set oldq to ship:q.
      wait 0.1.
      set newq to ship:q.
    }

    print "Max-Q".
    wait 24.
    for eng in engList { set eng:thrustlimit to 100. }
    for eng in engList1 { set eng:thrustlimit to 90. }
    lock throttle to 2*twr.
    print "Throttle up all engines".
    
    //Booster Separation
    wait until ship:altitude > 27500.
    set thr to throttle.
    lock throttle to thr.
    set now to time:seconds.
    set t to time:seconds - now.
    set throttle1 to max(0, thr-t/3).
    until t > 2.5 {
      for eng in engList { set eng:thrustlimit to throttle1*100. }
      set t to time:seconds - now.
      set throttle1 to max(0, thr-t/3).
      wait 0.1.
    }

    print "BECO".
    stage.
    lock throttle to 1.73 * twr.
    print "Throttle up center core".

    //Center Core Separation   
    wait until ship:altitude > 59000.
    set now to time:seconds.
    lock t to time:seconds - now.
    set thr to throttle.
    lock throttle to max(0, thr-t/1).
    print "MECO".
    rcs on.
    wait 4.
    lights on.
    toggle ag2.
    set ship:control:fore to 1.
    wait 0.1.
    stage.
    wait 3.
    lock throttle to 0.02.
    stage.
    wait 1.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to min(0.5, t/1).
    set ship:control:fore to 0.
    print "SES-1".
    wait 5.
    stage.

    //Fairing separation
    wait until ship:altitude > 70000.
    stage.
    print "Fairing Separation Confirmed!".
    wait 3.
    set thr to 0.5.
    lock throttle to thr.
    set pitch to 35.
    lock steering to heading(Azimuth, pitch).
    set targeteta1 to 90.
    set pid1 to pidloop(0.4,0.02,0.02, 0.05,1).
    set pid1:setpoint to targeteta1.
    set pid2 to pidloop(0.12,0.05,0.03, -45,65).
    set pid2:setpoint to TargetPe*1.12.
    until ship:apoapsis > TargetPe*1.1 {    
      set thr to pid1:update(time:seconds,eta:apoapsis).  
      set pitch to pid2:update(time:seconds,ship:apoapsis).  
      wait 0.01.
    }  
 
    set targeteta2 to 15.
    set pid1:setpoint to targeteta2.
    until ship:apoapsis >= TargetAp and ship:periapsis >= TargetPe*0.95 {
      set thr to pid1:update(time:seconds,eta:apoapsis).  
      set pitch to pid2:update(time:seconds,ship:apoapsis).
      set targeteta2 to (((TargetPe-ship:periapsis)/targeteta1)/targeteta1)+10.
      set pid1:setpoint to targeteta2.
      set pid2:setpoint to TargetPe*1.12.
      if ship:verticalspeed < 5 {
        set pid1 to pidloop(0.005,0.001,0.001, 0.25,1).
        set pid2 to pidloop(1.55,0.3,0.01, -10,30).
        set pid1:setpoint to 5.
        set pid2:setpoint to 5.
        set pitch to pid2:update(time:seconds, ship:verticalspeed).
        set thr to pid1:update(time:seconds,ship:verticalspeed).
      }

      wait 0.01.
    }

    set rm to 3.
  }

  wait 0.
  if rm = 3 {
    lock throttle to 0.
    unlock steering.
    wait 0.1.
    set ship:control:fore to -1.
    wait 1.
    set ship:control:fore to 0.
    run maneuvernode2.ks.
    set rm to 4.
  }

  if rm = 4 {
    run payloaddeploy.ks.
  }

  set done to True.
  break.
}