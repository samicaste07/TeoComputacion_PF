# bool, operadores logicos, impresion de bool (True/False) y precedencia de not
a = 5
b = 0
p = a > 3 and b == 0
q = not p or a < 0
print(p)
print(q)
print(not a == b)
print((not a) == b)
print(p == q)
r = True
r = not r
print(r)
if not b:
    print("b es cero")
if p and not q or False:
    print("p y no q")
t = a > 1 and a < 10
print(t)
