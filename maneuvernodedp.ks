        set TargetPe to 170000.
        rcs on.
        set TargetVelocity to ship:body:mu * (2 / (ship:body:radius + TargetPe) - (1 / ship:orbit:semimajoraxis)).
        set nodeTime to eta:apoapsis + time:seconds.
        set nodedv to velocityat(ship, nodeTime):orbit:mag - TargetVelocity.
        set nd to node(nodeTime, 0, 0, nodedv).
        add nd.
        print "Node in:" + round(nd:eta) + ", DeltaV:" + round(nd:deltav:mag).
        set max_acc to 816 / ship:mass.
        set burn_duration to nd:deltav:mag / max_acc.
        print "Crude estimated burn duration:" + round(burn_duration) + "s".
        wait until nd:eta <= (burn_duration / 2 + 60).
        set np to nd:deltav.
        lock steering to np.

        wait until vang(np, ship:facing:vector) < 0.25.

        wait until nd:eta <= (burn_duration / 2).

        set tset to 0.
        lock throttle to tset.

        set done to False.
        set dv0 to nd:deltav.
        until done 
        {
            set max_acc to 816 / ship:mass.

            set tset to min(nd:deltav:mag / max_acc,1).

            if vdot(dv0, nd:deltav) < 0 
            {
                print "End burn, remain dv" + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
                lock throttle to 0.
                break.
            }

            if nd:deltav:mag < 0.1 
            {
                print "Finalizing burn, remain dv" + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
                wait until vdot(dv0, nd:deltav) < 0.5.
                lock throttle to 0.
                print "End burn, remain dv" + round(nd:deltav:mag,1) + "m/s, vdot: " + round(vdot(dv0, nd:deltav),1).
                set done to True.
            }
            
        }

        unlock steering.
        unlock throttle.
        wait 1.
        remove nd.