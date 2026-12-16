# if-else anidados en tres niveles, recorridos con un while
n = 0
while n < 8:
    if n > 1:
        if n > 3:
            if n > 5:
                print("grande")
            else:
                print("mediano")
        else:
            if n == 2:
                print("dos")
            else:
                print("tres")
    else:
        print("chico")
    n = n + 1
