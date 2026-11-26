clearscreen.
on ag10 {
    aborttest().
}

prep().
fuel().
test().
detanking().


function statedetect {
  for eng in engList {
    if eng:thrustlimit < 0.1 {
        eng:shutdown.
    }

    if eng:thrustlimit > 0.1 {
        eng:activate.
    }
  }
}

function statedetectship {
   if sea = 1   {
       for eng in shipSeaEngines {
            if eng:thrustlimit < 0.1 {
                eng:shutdown.
            }

            if eng:thrustlimit > 0.1 {
                eng:activate.
            }
        }
    }

   if vac = 1 {
       for eng in shipVacEngines {
            if eng:thrustlimit < 0.1 {
                eng:shutdown.
            }

            if eng:thrustlimit > 0.1 {
                eng:activate.
            }
        }
    }
}

function boosterengines {
    if ign = 1 {
        for eng in engList { set eng:thrustlimit to 0. }
        for eng in engList { eng:activate. }
        set command to time:seconds.
        set commandtime to time:seconds - command.
        until commandtime > 3 {
            set commandtime to time:seconds - command.
            set sealim to (commandtime-0.28)*320.
            if commandtime < 0.3 {
                set sealim to 1.
            }

            for eng in centerEngines { set eng:thrustlimit to sealim. }
            for eng in innerEngines { set eng:thrustlimit to sealim. }

            if commandtime > 1 {
                set ship:partstagged("Vector13")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector14")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector16")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector17")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector18")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector20")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector21")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector22")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector24")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector25")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector26")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector28")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector29")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector30")[0]:thrustlimit to sealim-320.
                set ship:partstagged("Vector32")[0]:thrustlimit to sealim-320.
            }

            if commandtime > 1.8 {
                set ship:partstagged("Vector15")[0]:thrustlimit to sealim-640.
                set ship:partstagged("Vector19")[0]:thrustlimit to sealim-640.
                set ship:partstagged("Vector23")[0]:thrustlimit to sealim-640.
                set ship:partstagged("Vector27")[0]:thrustlimit to sealim-640.
                set ship:partstagged("Vector31")[0]:thrustlimit to sealim-640.
            }

            printing().
            statedetect().
        }

        for eng in engList { set eng:thrustlimit to 100. }
   } else if ign = 0 {
        if not engineabortmode = 1 { for eng in engList { eng:shutdown. }}
        set command to time:seconds.
        set commandtime to time:seconds - command.
        until commandtime > 1 {
            set commandtime to time:seconds - command.
            set sealim to 100-commandtime*320.
            if commandtime > 0.5 {
                set sealim to 1.
            }

            for eng in engList { set eng:thrustlimit to sealim. }
        }

        lock throttle to 0.
        wait 0.01.
        for eng in engList { set eng:thrustlimit to 100. }
   }
}


function starshipengines {
   if ign = 1 {
        set engS1:thrustlimit to 0.
        set engS2:thrustlimit to 0.
        set engS3:thrustlimit to 0.
        set engS4:thrustlimit to 0.
        set engS5:thrustlimit to 0.
        set engS6:thrustlimit to 0.
        if vac = 1 {
            engS4:activate.
            engS5:activate.
            engS6:activate.    
        }

        
        if sea = 1 {
            engS1:activate.
            engS2:activate.
            engS3:activate.
        }

        set command to time:seconds.
        set commandtime to time:seconds - command.
        until commandtime > 2.2 {
            set commandtime to time:seconds - command.
            set sealim to (commandtime-0.96)*320.
            set vaclim to (commandtime-0.25)*320. 
            if commandtime < 0.3 { 
                set vaclim to 1.
                set sealim to 0.
            }

            set engS4:thrustlimit to vaclim.
            set engS5:thrustlimit to vaclim.
            set engS6:thrustlimit to vaclim.
            if commandtime > 0.6 and commandtime < 1 {
                set sealim to 1.
            }
    
            set engS1:thrustlimit to sealim.
            set engS2:thrustlimit to sealim.
            set engS3:thrustlimit to sealim.
        }

        for eng in shipSeaEngines { set eng:thrustlimit to 100. }
        for eng in shipVacEngines { set eng:thrustlimit to 100. }
        printing().
        statedetectship().
        
   } else if ign = 0 {
        if not engineabortmode = 1 { 
            for eng in shipSeaEngines { eng:shutdown. }
            for eng in shipVacEngines { eng:shutdown. }
        }

        set command to time:seconds.
        set commandtime to time:seconds - command.
        until commandtime > 1.5 {
            set commandtime to time:seconds - command.
            set sealim to 100-commandtime*320.
            set vaclim to 100-commandtime*320. 
            if commandtime > 0.5 { 
                set sealim to 1.
                set vaclim to 1.
            }
     
            set engS1:thrustlimit to sealim.
            set engS2:thrustlimit to sealim.
            set engS3:thrustlimit to sealim.
            set engS4:thrustlimit to vaclim.
            set engS5:thrustlimit to vaclim.
            set engS6:thrustlimit to vaclim.
        }

        lock throttle to 0.
        wait 0.01.
        for eng in shipSeaEngines { set eng:thrustlimit to 100. }
        for eng in shipVacEngines { set eng:thrustlimit to 100. }
   }
}

function prep {
    ag1 on.
    ag2 on.
    ag3 on.
    ag4 on.
    ag6 on.
    print "Welcome to Starship Test Software!".
    print "Running hardware, preparings for software...".
    set teststatus to "Preparations".
    wait until teststatus = "Preparations".
    set goal to "Static Fire". /// Cryo, Static Fire, Spin Prime, WDR
    set vehicle to "Starship". /// Starship/Booster/Both(Both only Cryo and WDR)
    set launchsite to "Massey". /// Pad/Massey
    set engineabortmode to 0.
    if goal = "Spin Prime" or goal = "Static Fire" {
        set length to 57.     /// Length
        if vehicle = "Starship" {
            set vac to 1.      /// Vacs 1/0
            set sea to 1. /// Sea level 1/0
            set vacnum to 3.   /// Vacs number 
            set seanum to 3.   /// Sea level number
        } 
        if goal = "Static Fire" {
            set n to 1.
            if vehicle = "Starship" {
                lock tthr to twr()*0.9.
            } else {
                lock tthr to 1.
            }
        } else if goal = "Spin Prime" {
            set n to 99.
            set tthr to 0.01.
        }
    }

    if vehicle = "Starship" {
        set engS1 to ship:partstagged("VectorS1")[0].
        set engS2 to ship:partstagged("VectorS2")[0].
        set engS3 to ship:partstagged("VectorS3")[0].
        set engS4 to ship:partstagged("VectorVac1")[0].
        set engS5 to ship:partstagged("VectorVac2")[0].
        set engS6 to ship:partstagged("VectorVac3")[0].
        set hts to ship:partsnamed("externalTankRound").
        set ftemet to ship:partstagged("ftemet")[0].
        set ftelox to ship:partstagged("ftelox")[0].
        set r1 to hts[0].
        set r2 to hts[1].
        set r3 to r1:resources.
        set r4 to r2:resources.
        set r5 to r3[0].
        set r6 to r3[1].
        set r7 to r4[0].
        set r8 to r4[1].

        set shipSeaEngines to list().
        set i to 0.
        until i >= 3 {
            set i to i + 1.
            shipSeaEngines:add(ship:partstagged("VectorS" + i)[0]).
        }

        set shipVacEngines to list().
        set i to 0.
        until i >= 3 {
            set i to i + 1.
            shipVacEngines:add(ship:partstagged("VectorVac" + i)[0]).
        }

        set ign to 0.
        starshipengines().
        set sas to true.
        wait 0.01.
        set sasmode to "radialout".
    } else if vehicle = "Booster" {
        set fte to ship:partstagged("fte").
        set bt to ship:partsdubbed("bts")[0].
        set rb1 to bt:resources.
        set rb2 to rb1[0].
        set rb3 to rb1[1].
        set engList to list().
        set i to -1.
        until i >= 32 {
            set i to i + 1.
            engList:add(ship:partstagged("Vector" + i)[0]).
        }

        set centerEngines to list().
        set i to -1.
        until i >= 2 {
            set i to i + 1.
            centerEngines:add(ship:partstagged("Vector" + i)[0]).
        }

        set innerEngines to list().
        set i to 2.
        until i >= 12 {
            set i to i + 1.
            innerEngines:add(ship:partstagged("Vector" + i)[0]).
        }

        set outerEngines to list().
        set i to 12.
        until i >= 32 {
            set i to i + 1.
            outerEngines:add(ship:partstagged("Vector" + i)[0]).
        }

        for eng in engList { eng:shutdown. }
    } else if vehicle = "Both" {
        set engS1 to ship:partstagged("VectorS1")[0].
        set engS2 to ship:partstagged("VectorS2")[0].
        set engS3 to ship:partstagged("VectorS3")[0].
        set engS4 to ship:partstagged("VectorVac1")[0].
        set engS5 to ship:partstagged("VectorVac2")[0].
        set engS6 to ship:partstagged("VectorVac3")[0].
        set hts to ship:partsnamed("externalTankRound").
        set r1 to hts[0].
        set r2 to hts[1].
        set r3 to r1:resources.
        set r4 to r2:resources.
        set r5 to r3[0].
        set r6 to r3[1].
        set r7 to r4[0].
        set r8 to r4[1].
        set bt to ship:partsdubbed("bts")[0]. 
        set rb1 to bt:resources.
        set rb2 to rb1[0].
        set rb3 to rb1[1].
        set engList to list().
        set i to -1.
        until i >= 32 {
            set i to i + 1.
            engList:add(ship:partstagged("Vector" + i)[0]).
        }

        set shipSeaEngines to list().
        set i to 0.
        until i >= 3 {
            set i to i + 1.
            shipSeaEngines:add(ship:partstagged("VectorS" + i)[0]).
        }

        set shipVacEngines to list().
        set i to 0.
        until i >= 3 {
            set i to i + 1.
            shipVacEngines:add(ship:partstagged("VectorVac" + i)[0]).
        }

        set ign to 0.
        boosterengines().
        starshipengines().
    }


    if launchsite = "Pad" {
        set waterdeluge to ship:partstagged("waterdeluge")[0].
        set OLM to ship:partstagged("OLM")[0].
        set SQD to ship:partstagged("SQD")[0].
        set tower to ship:partstagged("Tower")[0].
    }

    print "Goal: " + goal.
    if defined length {
        print "Lenght: " + length + " Seconds".
    }

    print "Press 9".
    wait until ag9.
    set now to time:seconds.
    lock testtime to time:seconds - now.
    toggle ag9.
    set teststatus to "Fueling".
    print "Go for test".
}

function fuel {
    print "Beginning fueling".
    ag1 off.
    ag2 off.
    if vehicle = "Starship" {
        set r5:enabled to true.
        set r6:enabled to true.
        set r7:enabled to true.
        set r8:enabled to true.
    } else if vehicle = "Booster" {
        set rb2:enabled to true.
        set rb3:enabled to true.
    } else if vehicle = "Both" {
        set r5:enabled to true.
        set r6:enabled to true.
        set r7:enabled to true.
        set r8:enabled to true.
        set rb2:enabled to true.
        set rb3:enabled to true.
    }
    
    print "Awaiting for fueling end, press 9 to end".
    until ag9 {
        printing().
    }

    set teststatus to goal + " preparing".
    if launchsite = "Pad" {
       Tower:getmodule("ModuleEnginesFX"):doevent("activate engine").
    }

    if goal = "Static Fire" or goal = "Spin Prime" {
        if vehicle = "Starship" {
            set r5:enabled to false.
            set r6:enabled to false.
            set r7:enabled to false.
            set r8:enabled to false.
            ag4 off.
        } else if vehicle = "Booster" {
            set rb2:enabled to false.
            set rb3:enabled to false.
            ag3 off.
        }
    }

    toggle ag9.
    print "Fueling finished, press 9".
    until ag9 {
        printing().
    }

    if goal = "Static Fire" or goal = "Spin Prime" {
        ag1 on.
        ag2 on.
        if vehicle = "Starship" {
            ag4 on.
        } else if vehicle = "Booster" {
            ag3 on.
        }

        wait 3.
        set teststatus to goal + " go".
    } 
}

function test {
    if goal = "Static Fire" or goal = "Spin Prime" {
        set engineabortmode to 1.
        if vehicle = "Starship" {
            ag4 off.
            wait 2.
            set ign to 1.
            set n to time:seconds.
            lock t to time:seconds - n.
            lock throttle to tthr.
            starshipengines().
            print "Test began".
            until t >= length {
                clearscreen.
                print "Test lenght: " + round(t,1) + " Seconds".
                print "Current thrust: " + round(currentthrust(),2) + " kN".
                print "Max thrust: " + round(ship:maxthrust,2) + " kN".
                print "Target thrust: " + round(possiblethr()*tthr,2) + " kN".
                if t > 20 and t < 20.1 { set tthr to twr()*0.65. }
                if t > 40 { set tthr to twr()*0.9. }
            }

            set ign to 0.
            starshipengines().
            lock throttle to 0.
            wait 5.
        }

        if vehicle = "Booster" {
            ag3 off.
            lock throttle to tthr. 
            if goal = "Static Fire" {
                if launchsite = "Pad" {
                    waterdeluge:getmodule("ModuleEnginesFX"):doaction("activate engine", true).
                    OLM:getmodule("ModuleEnginesFX"):doevent("activate Engine").
                    Tower:getmodule("ModuleEnginesFX"):doevent("shutdown engine").
                }
                
                wait 1.
                set ign to 1.
                set n to time:seconds.
                lock t to time:seconds - n.
                boosterengines().
            } else if goal = "Spin Prime" {
                if launchsite = "Pad" {
                    OLM:getmodule("ModuleEnginesFX"):doevent("activate Engine").
                    Tower:getmodule("ModuleEnginesFX"):doevent("shutdown engine").
                }

                wait 1.
                set ign to 1.
                set n to time:seconds.
                lock t to time:seconds - n.
                for eng in engList { eng:activate. }
            }

            print "Test began".
            until t >= length {
                clearscreen.
                print "Test lenght: " + round(t,1) + " Seconds".
                print "Current thrust: " + round(currentthrust(),2) + " kN".
                print "Max thrust: " + round(ship:maxthrust,2) + " kN".
                print "Target thrust: " + round(ship:maxthrust*tthr,2) + " kN".
            }

            set ign to 0.
            lock throttle to 0.
            boosterengines().
        }
    } else if goal = "Cryo Test" or goal = "WDR" {
        Tower:getmodule("ModuleEnginesFX"):doevent("Shutdown Engine").
        toggle ag9.
        until ag9 {
            printing().
        }
    }
    
    print "Test completed".
    set teststatus to "Completed, detanking".
}

function detanking {
    print "Test status: " + teststatus.
    ag6 off.
    ag1 off.
    ag2 off.
    if (goal = "Static Fire" or goal = "Spin Prime") and launchsite = "Pad" {
        waterdeluge:getmodule("ModuleEnginesFX"):doaction("Shutdown Engine", true).
        OLM:getmodule("ModuleEnginesFX"):doevent("Shutdown Engine").
        Tower:getmodule("ModuleEnginesFX"):doevent("Activate Engine").
    }

    if vehicle = "Starship" {
        set r5:enabled to true.
        set r6:enabled to true.
        set r7:enabled to true.
        set r8:enabled to true.
        ftemet:getmodule("ModuleResourceDrain"):doaction("drain",true).
        ftelox:getmodule("ModuleResourceDrain"):doaction("drain",true).
        ag4 on.
    } else if vehicle = "Booster" {
        set rb2:enabled to true.
        set rb3:enabled to true.
        fte[0]:getmodule("ModuleResourceDrain"):doaction("drain",true).
        fte[1]:getmodule("ModuleResourceDrain"):doaction("drain",true).
        ag3 on.
    } else if vehicle = "Both" {
        set r5:enabled to true.
        set r6:enabled to true.
        set r7:enabled to true.
        set r8:enabled to true.
        set rb2:enabled to true.
        set rb3:enabled to true.
        ftemet:getmodule("ModuleResourceDrain"):doaction("drain",true).
        ftelox:getmodule("ModuleResourceDrain"):doaction("drain",true).
        fte[0]:getmodule("ModuleResourceDrain"):doaction("drain",true).
        fte[1]:getmodule("ModuleResourceDrain"):doaction("drain",true).
        Tower:getmodule("ModuleEnginesFX"):doevent("Activate Engine").
        ag4 on.
        ag3 on.
    }
    
    wait 1.
    toggle ag9.
    until ship:liquidfuel < 200 and ship:oxidizer < 200 {
        printing().
    }

    print "Vehicle has been detanked".
    unlock steering.
    set ign to 0.
    set engineabortmode to 0.
    if vehicle = "Starship" { starshipengines(). }
    if vehicle = "Booster" { boosterengines(). }
    if vehicle = "Both" { starshipengines(). boosterengines(). }
    ag1 on.
    ag2 on.
    ag3 on.
    ag4 on.
    ag6 on.
    if launchsite = "Pad" { Tower:getmodule("ModuleEnginesFX"):doevent("Shutdown Engine"). }
    
}

function printing {
    clearscreen.
    print "Time from test beginning: " + round(testtime,1) + " Seconds".
    print "Test status: " + teststatus.
    print "Goal: " + goal.
    if defined length { print "Lenght of test: " + length + " Seconds". }
    print "Time(KSC): " + time:clock.
    wait 0.1.
}

function aborttest {
    print "Abort".
    set ign to 0.
    if vehicle = "Starship" { starshipengines(). }
    if vehicle = "Booster" { boosterengines(). }
    if vehicle = "Both" { starshipengines(). boosterengines(). }
    lock throttle to 0.
    set ship:control:pilotmainthrottle to 0.
    unlock steering.
    unlock throttle.
    set teststatus to "Detanking".
    detanking().
}

function possiblethr {
    if vehicle = "Starship" {
        activeengineship().
        engnumcheckship().
        if sea = 1 and vac = 1 { 
            return testengsea*currentengnumsea+testengvac*currentengnumvac. 
        } else if vac = 1  { 
            return testengvac*currentengnumvac. 
        } else if sea = 1 {
            return testengsea*currentengnumsea.
        }
    } else if vehicle = "Booster" {
        engnumcheck().
        return activeengine()*currentengnum.
    }
}


function engnumcheck {
    set curthr to 0.
    for eng in engList { set curthr to curthr + eng:possiblethrust. }
    if activeengine() > 0 {
        set currentengnum to round(curthr/activeengine(),0).
    } else {
        set currentengnum to 0.
    }

    return currentengnum.
}


function engnumcheckship {
    set curthrsea to 0.
    activeengineship().
    for eng in shipSeaEngines { set curthrsea to curthrsea + eng:possiblethrust. }
    if testengsea > 0 {
        set currentengnumsea to round(curthrsea/testengsea,0).
    } else {
        set currentengnumsea to 0.
    }

    set curthrvac to 0.
    for eng in shipVacEngines { set curthrvac to curthrvac + eng:possiblethrust. }
    if testengvac > 0 {
        set currentengnumvac to round(curthrvac/testengvac,0).
    } else {
        set currentengnumvac to 0.
    }
}


function activeengine {  
    local i is 0.
    set testeng to engList[i]:possiblethrust.
    until testeng > 0 or i = 32 {
        set i to min(32, i + 1).
        set testeng to engList[i]:possiblethrust.
    }

    return testeng.
}

function activeengineship {
    local i is 0.
    set testengsea to shipSeaEngines[i]:possiblethrust.
    until testengsea > 0 or i = 2 {
        set i to min(2, i + 1).
        set testengsea to shipSeaEngines[i]:possiblethrust.
    }

    set i to 0.
    set testengvac to shipVacEngines[i]:possiblethrust.
    until testengvac > 0 or i = 2 {
        set i to min(2, i + 1).
        set testengvac to shipVacEngines[i]:possiblethrust.
    }

}


function currentthrust {
    local thr is 0.
    if vehicle = "Starship" {
       for eng in shipSeaEngines { set thr to thr + eng:thrust. } 
       for eng in shipVacEngines { set thr to thr + eng:thrust. }
    } else if vehicle = "Booster" {
       for eng in engList { set thr to thr + eng:thrust. }
    }

    return thr.
}

function twr {
    set g to body:mu / body:radius^2.
    if ship:availablethrust > 0 {
        return ship:mass * g / (possiblethr()+0.00001).
    }  else if ship:availablethrust = 0 {
        return 0.
    }
}