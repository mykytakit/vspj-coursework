T0 = 5
I = T0
T1 = 10
T2 = -T1
J = T2
T3 = 1
FLAG = T3
L1:
T4 = 0
T5 = I > T4
if not T5 goto L2
T6 = !FLAG
if not T6 goto L3
T7 = J + I
J = T7
T8 = 0
T9 = J < T8
if not T9 goto L4
T10 = -I
I = T10
T11 = 0
FLAG = T11
goto L5
L4:
T12 = 1
T13 = I - T12
I = T13
L5:
goto L6
L3:
T14 = J - I
J = T14
T15 = 1
T16 = I - T15
I = T16
L6:
goto L1
L2:
T17 = 5
T18 = -T17
T19 = J + T18
RESULT = T19
