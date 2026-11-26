//Settings
clearscreen.
set TargetAp to 300000.
set Azimuth to 180.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,40).
set startsteer to lookDirUp(up:forevector, ship:facing:topvector).
set PitchKickAngle to heading(Azimuth,88).
set PitchKickAlt to 350.
set GravityTurnAlt to 1560.
set rm to 1.
print "Running hardware...".
wait 5.
set n to time:seconds + 55.
lock t to n - time:seconds.
until t < 10.01 {
  clearscreen.
  print "Left: " + t + " Seconds".
  wait 0.5.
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
  wait 3.5.
  stage.
  lock throttle to 0.01.
  wait 1.5.
  set now to time:seconds.
  lock t to time:seconds - now.
  lock throttle to min(1, t/2).
  print "Ignition!".
  wait 2.5.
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
    lock gravityturn to max(55, 90 * (1 - ship:altitude / 50000)).
    lock steering to heading(Azimuth, gravityturn).
    print "Gravity Turn".

    wait until ship:altitude > 2110.
    lock throttle to 1.5 * twr.

    wait until ship:altitude > 5610.
    print "Max-Q".
    lock throttle to 0.61.
    
    //Stage separation
    wait until ship:altitude > 31800.
    set now to time:seconds.
    lock t to time:seconds - now.
    lock throttle to max(0, 0.61-t/2).
    print "MECO".
    rcs on.
    wait 3.5.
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

    //Fairing separation
    wait until ship:altitude > 53060.
    stage.
    print "Fairing Separation Confirmed!".
    wait 3.
    lock throttle to 0.5.
    lock steering to heading(Azimuth,25).

    wait until ship:apoapsis > 150000.
    lock steering to heading(Azimuth, 10).

    wait until ship:apoapsis > 215000.
    lock steering to heading(Azimuth, -2).

    wait until ship:apoapsis > TargetAp - 100.
    lock throttle to 0.
    set ship:control:fore to -1.
    wait 1.5.
    set ship:control:fore to 0.
    set rm to 3.
  }

  //Payload deploying
  if rm = 3 {
    switch to 0.
    run maneuvernodes.
    set rm to 4.
  }

  if rm = 4 {
    switch to 0.
    run payloaddeployrd.
  }

  set done to True.
  break.
}