set done to false.
until done {
    clearscreen.
    lock steering to prograde.
    wait until vang(ship:facing:vector, ship:velocity:orbit)<0.25.
    wait 5.
    unlock steering.
    set ship:control:starboard to 0.1.
    wait 1.
    set ship:control:starboard to 0.
    set n to 96.
    set t to time:seconds + n.
    lock c to t - time:seconds.
    until c < 0.00001 {
        clearscreen.
        print "To beginning of deploy sequence left: " + c + " Seconds".
    }

    set f to 0.
    until f = 8 {
        set n to 21.
        set t to time:seconds + n.
        lock c to t - time:seconds.
        until c < 0.00001 {
            clearscreen.
            print "Next deploy in " + c + " Seconds".
            wait 0.5.
        }

        stage.
        set f to f+1.
        print "Payload Number " + f + " Deploy Confirmed!".
        wait 0.5.
    }

    print "Deploy Sequence Ended".
    set n to 360.
    set t to time:seconds + n.
    lock c to t - time:seconds.
    until c < 0.00001 {
        clearscreen.
        print "To beginning of deploy sequence left: " + c + " Seconds".
    }

    set f to 0.
    until f = 5 {
        set n to 24.
        set t to time:seconds + n.
        lock c to t - time:seconds.
        until c < 0.00001 {
            clearscreen.
            print "Next deploy in " + c + " Seconds".
            wait 0.5.
        }

        stage.
        set f to f+1.
        print "Payload Number " + t + " Deploy Confirmed!".
        wait 0.5.
    }

    print "Deploy Sequence Ended, Mission Completed".
}