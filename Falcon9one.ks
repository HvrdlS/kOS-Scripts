//Settings
clearscreen.
set TargetAp to 160000.
set AfterStageSteer to heading(90,30).
set startsteer to heading(90,90).
set PitchKickAngle to heading(90,86).
set PitchKickAlt to 460.
set GravityTurnAlt to 3060.
set rm to 1.
print "Running hardware...".
wait 5.
print "Press 0 for: GO for launch".
wait until ag10.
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
    wait 2.
    stage.
    wait 1.
    stage.
    print "Liftoff!".
    set rm to 2.
    wait 0.

    //Ascent
    wait 0.
    if rm = 2 {
        wait until ship:altitude > PitchKickAlt.
        lock steering to PitchKickAngle.
        print "PitchKick!".

        wait until ship:altitude > GravityTurnAlt.
        lock steering to srfprograde.
        print "Gravity Turn".

        wait until ship:altitude > 6560.
        print "Max-Q".

        wait until stage:liquidfuel < 0.1.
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

        wait until ship:altitude > 45000.
        stage.
        print "Fairing Separation Confirmed!".
        lock throttle to 0.9.
        set rm to 3.
        wait 0.

        wait until ship:apoapsis > 57500.
        lock steering to heading(90,25).

        wait until ship:apoapsis > 90000.
        lock steering to prograde.
        lock throttle to 0.9.
    }

    //Make Apoapsis
    wait 0.
    if rm = 3 {
      wait until ship:apoapsis > 105000.
      lock steering to heading(90,-35).
      lock throttle to 0.7.

      wait until ship:apoapsis > 145000.
      lock steering to heading(90, -60).
      
      wait until ship:apoapsis > TargetAp.
      lock throttle to 0.
      lock steering to prograde.
      print "SECO-1". 
    }

    //Payload deploying
    run payloaddeploydragon.ks.