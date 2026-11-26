until false {
    main().

    function main {
     clearscreen.
     until maxthrust > 0.1 {
         preflight().
        }

     ascent().
     ap().
     when ship:verticalspeed < -0.1 then {
         descent().
         wait until ship:verticalspeed > -0.01.
         land().
        }
    }

    function preflight {
        set targetAp to 870.
        lock altit to alt:radar.
        lock steering to heading(90,90).
        rcs on.
        print "Press 0 for:Go for launch!".
        wait until ag10.
        lock throttle to 0.
        stage.
        wait 5.
        lock throttle to 1.
        stage.
        wait 1.
        print "Liftoff!".
    }

    function ascent {
     lock steering to heading(90, 70).
     wait until ship:apoapsis > targetAp.
     lock throttle to 0.
     print "Burnout!".
    }

    function ap {
        lock steering to srfprograde.
        wait until ship:verticalspeed < 2.
        stage.
        print "Trunk deploy".
    }

    function descent {
        lock steering to srfretrograde.
        wait until vang(ship:facing:vector, -ship:velocity:surface) < 30.
        stage.
        print "Drogue deploy".
        
        wait until altit < 500.
        toggle ag8.
        stage.
        print "Main deploy".
        unlock steering.
    }

    function land {
        print "We landed!".
        unlock steering.
        unlock throttle.
        sas off.
        rcs off.
    }
}