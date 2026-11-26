//Settings
clearscreen.
set TargetAp to 750000.
lock myvel to ship:velocity:surface.
set Azimuth to 180.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
lock gravityturn to max(45, 90 * (1 - ship:altitude / 30000)).
set AfterStageSteer to heading(Azimuth,30).
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
set PitchKickAlt to 460.
set GravityTurnAlt to 3560.
set rm to 1.
print "Running hardware...".
wait 5.
print "Press 0 for: GO for launch".
wait until ag10.
until false {
  //Liftoff
  print "Ready for launch".
  wait 0.
  lock steering to startsteer.
  sas off.
  wait 4.
  stage.
  print "Water Deluge System Activated!".
  wait 2.
  stage.
  lock throttle to 0.01.
  wait 1.
  lock throttle to 1.
  print "Ignition!".
  wait 3.
  stage.
  print "Liftoff!".
  set rm to 2.
  wait 0.

  //Ascent
  wait 0.
  if rm = 2 {
    wait until ship:altitude > PitchKickAlt - 150.
    lock steering to heading(Azimuth, 90).
    
    wait until ship:altitude > PitchKickAlt.
    lock steering to PitchKickAngle.
    print "PitchKick!".

    wait until ship:altitude > GravityTurnAlt.
    lock steering to heading(Azimuth, gravityturn).
    lock throttle to 1.35 * twr.
    print "Gravity Turn".

    wait until ship:altitude > 6560.
    print "Max-Q".
    lock throttle to 1.

    wait until ship:altitude > 25000.
    lock throttle to 0.5.
    
    //Stage separation
    wait until ship:altitude > 32000.
    lock throttle to 0.
    print "MECO".
    rcs on.
    wait 3.
    stage.
    lock throttle to 1.
    wait 3.
    lock throttle to 0.05.
    stage.
    wait 1.
    lock throttle to 1.
    print "SES-1".
    lock steering to AfterStageSteer.
    wait 5.
    stage.

    //Continuing ascent
    wait until ship:apoapsis > 57500.
    lock steering to heading(Azimuth,25).

    //Fairing separation
    wait until ship:altitude > 55000.
    stage.
    print "Fairing Separation Confirmed!".
    lock throttle to 0.8.
    set rm to 3.
    wait 0.

    //Continuing Ascent
    wait until ship:apoapsis > 90000.
    lock steering to prograde.
    lock throttle to 0.75.
  }

  //Making Apoapsis and then orbit
  wait 0.
  if rm = 3 {
    wait until ship:apoapsis > TargetAp.
    lock throttle to 0.
    run maneuvernode.ks.
    set rm to 4.
  }

  //Payload deploying
  if rm = 4{
    run payloaddeploy.ks.
  }

  break.
}