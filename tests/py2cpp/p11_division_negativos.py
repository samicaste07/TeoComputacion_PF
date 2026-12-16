from math import factorial

# Division entera con negativos: // de Python redondea hacia abajo
a = -7
b = 2
print(a // b)
print(7 // -2)
print(-7 // -2)
print(-8 // 2)
print(0 // -5)
c = (a - 10) // (b + 1)
print(c)
print(a // b // 2)
i = -10
while i <= 10:
    print(i // 3)
    i = i + 4
x = -7.5
print(x // 2)
print(7.5 // -2)
print(-8.0 // 2)
print(-factorial(5) // 7)
