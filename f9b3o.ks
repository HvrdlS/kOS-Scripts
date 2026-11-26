//Settings
clearscreen.
set TargetAp to 300000.
set Azimuth to 90.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,30).
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
lock gravityturn to max(50, 90 * (1 - ship:altitude / 30000)).
set PitchKickAlt to 460.
set GravityTurnAlt to 2560.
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

        wait until ship:altitude > 15000.
        lock throttle to 0.75.

        wait until ship:altitude > 25000.
        lock throttle to 0.5.
        
        //Stage separation
        wait until ship:altitude > 32000.
        lock throttle to 0.
        print "MECO".
        rcs on.
        wait 3.
        toggle ag2.
        wait 1.5.
        stage.
        set ship:control:fore to 0.99.
        wait 3.
        lock throttle to 0.05.
        stage.
        wait 1.
        lock throttle to 1.
        set ship:control:fore to 0.
        print "SES-1".
        lock steering to AfterStageSteer.
        wait 5.
        stage.

        //Continuing ascent
        wait until ship:apoapsis > 50500.
        lock steering to heading(Azimuth,25).

        //Fairing separation
        wait until ship:altitude > 55000.
        stage.
        print "Fairing Separation Confirmed!".
        lock throttle to 0.9.
        set rm to 3.
        wait 0.

        //Continuing Ascent
        wait until ship:apoapsis > 90000.
        lock steering to heading(Azimuth, 0).
        lock throttle to 0.85.
    }

    //Making Apoapsis and then orbit
    wait 0.
    if rm = 3 {
       wait until ship:apoapsis > TargetAp.
       lock throttle to 0.
       run maneuvernodeo.ks.
       set rm to 4.
    }

    //Payload deploying
    if rm = 4 {
      run payloaddeployo.ks.
    }

    break.
}