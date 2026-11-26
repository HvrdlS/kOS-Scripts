//Settings
clearscreen.
set TargetAp to 90000.
lock myvel to ship:velocity:surface.
set Azimuth to 90.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,20).
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
set PitchKickAlt to 460.
set GravityTurnAlt to 2560.
set rm to 1.
print "Running hardware...".
wait 5.
print "Press 0 for: GO for launch".
wait until ag10.
set done to False.
until false {
  //Liftoff
  print "Ready for launch".
  wait 0.
  lock steering to startsteer.
  sas off.
  wait 1.
  stage.
  print "Water Deluge System Activated!".
  wait 2.
  stage.
  lock throttle to 0.01.
  wait 1.
  set now to time:seconds.
  lock t to time:seconds - now.
  lock throttle to min(1, t/4).
  print "Side Boosters Ignition!".
  wait 5.
  stage.
  print "Center Core Ignition!".
  wait 1.
  stage.
  print "Liftoff!".
  set engList to ship:partstagged("CE").
  set rm to 2.
  wait 0.

  //Ascent
  wait 0.
  if rm = 2 {
    wait 2.
    lock throttle to 0.95.
    wait until ship:altitude > PitchKickAlt - 150.
    lock steering to heading(Azimuth, 90).
    
    wait until ship:altitude > PitchKickAlt.
    lock steering to PitchKickAngle.
    for eng in engList { set eng:thrustlimit to 60. }
    print "PitchKick!".
    print "Throttle down center core".

    wait until ship:altitude > GravityTurnAlt.
    lock gravityturn to max(30, 90 * (1 - ship:altitude / 70000)).
    lock steering to heading(Azimuth, gravityturn).
    print "Gravity Turn".

    wait until ship:altitude > 3560.
    lock throttle to 1.35 * twr.
    print "Throttle Down all engines".

    wait until ship:altitude > 6560.
    print "Max-Q".

    wait until ship:altitude > 8500.
    lock throttle to 0.75.
    print "Throttle up all engines".

    wait until ship:altitude > 29500.
    lock throttle to 0.3.
    
    //Booster Separation
    wait until ship:altitude > 30000.
    lock throttle to 0.
    wait 0.5.
    print "BECO".
    stage.
    wait 0.5.
    for eng in engList { set eng:thrustlimit to 100. }
    lock throttle to 0.7.
    print "Throttle up center core".

    //Center Core Separation
    wait until ship:altitude > 42500.
    lock throttle to 0.3.
    
    wait until ship:altitude > 43000.
    lock throttle to 0.
    print "MECO".
    rcs on.
    wait 3.
    toggle ag2.
    wait 1.5.
    stage.
    set ship:control:fore to 1.
    wait 3.
    lock throttle to 0.01.
    stage.
    wait 2.
    lock throttle to 0.75.
    set ship:control:fore to 0.
    print "SES-1".
    lock steering to AfterStageSteer.
    wait 5.
    stage.

    //Continuing ascent
    wait until ship:apoapsis > 80000.
    lock steering to heading(Azimuth,0).

    //Fairing separation
    wait until ship:altitude > 57000.
    stage.
    print "Fairing Separation Confirmed!".
    lock throttle to 0.63.
    set rm to 3.
    wait 0.

    //Continuing Ascent
    wait until ship:apoapsis > 85000.
    lock steering to heading(Azimuth, -10).
    lock throttle to 0.65.

    wait until ship:apoapsis > 90000.
    lock steering to heading(Azimuth, -30).

    wait until ship:apoapsis > 100000.
    lock steering to heading(Azimuth, -45).
  }

  //Making Periapsis and then first orbit
  wait 0.
  if rm = 3 {
      wait until ship:periapsis > TargetAp - 10.
      lock throttle to 0.
      switch to 0.
      run maneuvernodefht1.ks.
      lock steering to prograde.
      set rm to 4.
  }

  if rm = 4 {
      switch to 0.
      run maneuvernodefht2.ks.
      set rm to 5.
  }

  //Payload deploying
  if rm = 5 {
    switch to 0.
    run payloaddeploy.ks.
  }

  set done to True.
  break.
}