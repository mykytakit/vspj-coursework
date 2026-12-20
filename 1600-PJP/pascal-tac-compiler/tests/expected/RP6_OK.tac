T0 = 1
A = T0
T1 = 0
B = T1
T2 = 0
RESULT = T2
T3 = 1
T4 = A == T3
if not T4 goto L1
T5 = 1
T6 = B == T5
if not T6 goto L2
T7 = 10
RESULT = T7
goto L3
L2:
T8 = 20
RESULT = T8
L3:
L1:
T9 = 2
T10 = A == T9
if not T10 goto L4
T11 = 0
T12 = B == T11
if not T12 goto L5
T13 = 30
RESULT = T13
goto L6
L5:
T14 = 40
RESULT = T14
L6:
L4:
