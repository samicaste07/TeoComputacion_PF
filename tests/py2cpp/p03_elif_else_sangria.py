# en Python no hay else colgante: la sangria decide a que if pertenece
a = 0
b = 1

# el else es del if interno
if a == 0:
    if b > 5:
        print("uno")
    else:
        print("dos")

# el else es del if externo
if a > 0:
    if b > 0:
        print("tres")
else:
    print("cuatro")

# cadena de elif con un if-else anidado
x = 0
while x < 5:
    if x == 0:
        print("cero")
    elif x == 1:
        print("uno")
    elif x == 2:
        print("dos")
    else:
        if x == 3:
            print("tres")
        else:
            print("otro")
    x = x + 1
