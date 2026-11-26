//Settings
clearscreen.
set TargetAp to 312500.
set Azimuth to 180.
lock g to constant:g * body:mass / body:radius^2.
lock twr to ship:mass * g / ship:availablethrust.
set AfterStageSteer to heading(Azimuth,55).
set startsteer to heading(90,90).
set PitchKickAngle to heading(Azimuth,85).
lock gravityturn to max(65, 90 * (1 - ship:altitude / 50000)).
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
        print "Gravity Turn".

        wait until ship:altitude > 3560.
        lock throttle to 1.35 * twr.

        wait until ship:altitude > 6560.
        print "Max-Q".

        wait until ship:altitude > 8000.
        lock throttle to 0.74.

        wait until ship:altitude > 33500.
        lock throttle to 0.3.
        
        //Stage separation
        wait until ship:altitude > 34000.
        lock throttle to 0.
        set ship:control:fore to 1.
        print "MECO".
        rcs on.
        wait 3.
        toggle ag2.
        wait 1.5.
        stage.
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
        wait until ship:apoapsis > 65500.
        lock steering to heading(Azimuth,45).

        //Fairing separation
        wait until ship:altitude > 55000.
        stage.
        print "Fairing Separation Confirmed!".
        lock throttle to 0.9.
        set rm to 3.
        wait 0.

        //Continuing Ascent
        wait until ship:apoapsis > 150000.
        lock steering to heading(Azimuth, 0).
        lock throttle to 0.7.
    }

    //Making Apoapsis and then orbit
    wait 0.
    if rm = 3 {
       wait until ship:apoapsis > 210000.
       lock steering to heading(Azimuth, -35).
       lock throttle to 0.5.

       wait until ship:apoapsis > 270000.
       lock steering to heading(Azimuth, -50).

       wait until ship:apoapsis > TargetAp.
       lock throttle to 0.
       set rm to 4.
    }

    //Maneuver Node
    if rm = 4 {
      run maneuvernodei.
      set rm to 5.
    }

    //Payload deploying
    if rm = 5 {
      run payloaddeployi.
    }

    set done to True.
    break.
}