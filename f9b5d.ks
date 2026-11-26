@clobberbuiltins on.
//Settings
clearscreen.
set TargetAp to 180000.
set TargetPe to 100000.
set Azimuth to 90.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set startsteer to lookDirUp(up:forevector, ship:facing:topvector).
set PitchKickAlt to 210.
set sec to 35.
set min to 26.
set hour to 5.
set clock to "05:26:35".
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
  wait 4.
  stage.
  print "Water Deluge System Activated!".
  wait 3.
  stage.
  lock throttle to 0.01.
  wait 1.
  set now to time:seconds.
  lock t to time:seconds - now.
  lock throttle to min(1, t/1).
  print "Ignition!".
  wait 1.
  stage.
  print "Liftoff!!Go Crew Dragon!!!".
  set rm to 2.
  wait 0.

  //Ascent
  wait 0.
  if rm = 2 {
    wait 5.
    print "Falcon 9 is cleared the towers...".
    wait until ship:altitude > PitchKickAlt - 50.
    lock steering to heading(Azimuth, 90).
    
    wait until ship:altitude > PitchKickAlt.
    lock gravityturn to 90-((((ship:apoapsis/TargetPe)^0.8))*90).
    lock steering to heading(Azimuth, gravityturn).
    print "Gravity Turn".

    wait until ship:altitude > 2150.
    lock throttle to 1.46 * twr.

    set oldq to ship:q.
    wait 0.1.
    set newq to ship:q.
    until newq < oldq {
      set oldq to ship:q.
      wait 0.1.
      set newq to ship:q.
    }

    print "Max-Q".
    wait 20.
    lock throttle to 2.8*twr.
    
    //Stage separation
    wait until ship:altitude > 35700.
    set now to time:seconds.
    lock t to time:seconds - now.
    set thr to throttle.
    lock throttle to max(0, thr-t/1).
    print "MECO".
    rcs on.
    wait 3.
    lights on.
    toggle ag2.
    stage.
    set ship:control:fore to 1.
    wait 5.
    lock throttle to 0.01.
    stage.
    wait 1.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to min(0.5, t/1).
    set ship:control:fore to 0.
    print "SES-1".
    wait 3.
    stage.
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

  if rm = 3 {
    lock throttle to 0.
    unlock steering.
    wait 0.1.
    set ship:control:fore to -1.
    wait 1.
    set ship:control:fore to 0.
    run payloaddeploycrewdragon.ks.
  }

  set done to True.
  break.
}