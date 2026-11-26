//Settings
clearscreen.
set TargetAp to 268500.
lock myvel to ship:velocity:surface.
set Azimuth to 185.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,25).
set startsteer to lookDirUp(up:forevector, ship:facing:topvector).
set PitchKickAngle to heading(Azimuth,87).
set PitchKickAlt to 210.
set GravityTurnAlt to 1000.
set sec to 15.
set min to 6.
set hour to 5.
set clock to "05:06:15".
set rm to 1.
print "Running hardware...".
wait 5.
set n to time:seconds + ((min-time:minute)*60)+(sec-time:second).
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
  sas off.
  wait 4.
  stage.
  print "Water Deluge System Activated!".
  wait 3.
  stage.
  lock throttle to 0.05.
  wait 2.
  set now to time:seconds.
  lock t to time:seconds - now.
  lock throttle to min(1, t/2).
  print "Ignition!".
  wait 1.
  stage.
  lock steering to startsteer.
  print "Liftoff!".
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
    lock steering to PitchKickAngle.
    print "PitchKick!".

    wait until ship:altitude > GravityTurnAlt.
    lock gravityturn to max(20, 90 * (1 - ship:altitude / 50000)).
    lock steering to heading(Azimuth, gravityturn).
    print "Gravity Turn".

    wait until ship:altitude > 2350.
    lock throttle to 1.35 * twr.

    wait until ship:altitude > 5810.
    lock throttle to min(2.5*twr,1).

    wait until ship:altitude > 6010.
    print "Max-Q".
    
    //Stage separation
    wait until ship:altitude > 31500.
    set now to time:seconds.
    lock t to time:seconds - now.
    set thr to throttle.
    lock throttle to max(0, thr-t/2).
    print "MECO".
    rcs on.
    wait 4.
    toggle ag2.
    wait 1.5.
    stage.
    set ship:control:fore to 1.
    wait 3.
    lock throttle to 0.01.
    stage.
    wait 1.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to min(0.7, t/1).
    set ship:control:fore to 0.
    print "SES-1".
    lock steering to AfterStageSteer.
    wait 3.
    stage.

    wait until ship:apoapsis > 78000.
    lock steering to heading(Azimuth,20).

    //Fairing separation
    wait until ship:altitude > 76000.
    stage.
    print "Fairing Separation Confirmed!".
    wait 3.
    lock throttle to 0.5.

    wait until ship:apoapsis > 75000.
    lock steering to heading(Azimuth, 15).

    wait until ship:apoapsis > 95000.
    lock steering to heading(Azimuth, 0).

    wait until ship:apoapsis > 120000.
    lock steering to heading(Azimuth, -25).
    set rm to 3.
  }

  //Making Apoapsis and then orbit
  wait 0.
  if rm = 3 {
    wait until ship:apoapsis > TargetAp - 10.
    lock throttle to 0.
    unlock steering.
    wait 0.1.
    set ship:control:fore to -1.
    wait 1.5.
    set ship:control:fore to 0.
    run maneuvernodegeo.ks.
    set rm to 4.
  }

  //Payload deploying
  if rm = 4 {
    run payloaddeployt.ks.
  }

  set done to True.
  break.
}