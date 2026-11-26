//Settings
clearscreen.
set TargetAp to 275000.
lock myvel to ship:velocity:surface.
set inc to 53.
set launchlat to ship:geoposition:lat.
set Azimuth to arcsin((cos(inc))/cos((launchlat))).
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,40).
set startsteer to lookDirUp(up:forevector, ship:facing:topvector).
set PitchKickAngle to heading(Azimuth,84).
set PitchKickAlt to 200.
set GravityTurnAlt to 1310.
set sec to 50.
set min to 14.
set hour to 0.
set clock to "00:14:50".
set rm to 1.
print "Running hardware...".
wait 1.
set n to time:seconds + (abs(hour-time:hour)*3600)+((min-time:minute)*60)+(sec-time:second).
lock t to (n - time:seconds)+10.
lock rclock to time:clock.
until rclock >= clock and rclock <= clock {
  clearscreen.
  print "Left: " + t + " Seconds".
  wait 0.001.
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
  lock throttle to 0.01.
  wait 1.5.
  set now to time:seconds.
  lock t to time:seconds - now.
  lock throttle to min(1, t/2).
  print "Ignition!".
  wait 1.5.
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
    wait until ship:altitude > 80.
    
    wait until ship:altitude > PitchKickAlt.
    lock steering to PitchKickAngle.
    print "PitchKick!".

    wait until ship:altitude > GravityTurnAlt.
    lock gravityturn to max(20, 90 * (1 - ship:altitude / 40000)).
    lock steering to heading(Azimuth, gravityturn).
    print "Gravity Turn".

    wait until ship:altitude > 3060.
    lock throttle to 1.35 * twr.

    wait until ship:altitude > 4210.
    lock throttle to min(3.1*twr,1).

    wait until ship:altitude > 6560.
    print "Max-Q".
    
    //Stage separation
    wait until ship:altitude > 33060.
    set now to time:seconds.
    lock t to time:seconds - now.
    set thr to throttle.
    lock throttle to max(0, thr-t/2).
    print "MECO".
    rcs on.
    wait 4.
    toggle ag2.
    wait 0.05.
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

    wait until ship:apoapsis > 58000.
    lock steering to heading(Azimuth,35).

    //Fairing separation
    wait until ship:altitude > 48000.
    stage.
    print "Fairing Separation Confirmed!".
    wait 3.
    lock throttle to 0.5.

    wait until ship:apoapsis > 71000.
    lock steering to heading(Azimuth,25).

    wait until ship:apoapsis > 90000.
    lock steering to heading(Azimuth,5).

    wait until ship:apoapsis > 105000.
    lock steering to heading(Azimuth, -5).

    wait until ship:apoapsis > 125000.
    lock steering to heading(Azimuth, -20).

    wait until ship:apoapsis > 200000.
    lock steering to heading(Azimuth, -55).
    
    wait until ship:apoapsis > TargetAp - 10.
    lock throttle to 0.
    set ship:control:fore to -1.
    wait 1.
    set ship:control:fore to 0.
    set rm to 3.
  }

  //Making Apoapsis and then orbit
  wait 0.
  if rm = 3 {
    run maneuvernodes.ks.
    set rm to 4.
  }

  if rm = 4 {
    run payloaddeploys.ks.
  }

  set done to True.
  break.
}