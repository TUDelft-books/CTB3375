---
jupytext:
  text_representation:
    extension: .md
    format_name: myst
    format_version: 0.13
    jupytext_version: 1.17.2
kernelspec:
  display_name: base
  language: python
  name: python3
---

# Guided exercise 1

Given the following structure

```{figure-start} ./guided_exercise_1/structure.svg
:figclass: sticky-margin
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

- $M_{\rm{p}} = 300 \, \rm{kNm}$
- $EI = 50 \, \rm{MNm}^2$
- Model for linear elasticity

```{figure-end}
```

Determine the $q-w_C$ diagram for the structure.

:::{note}
To use the interactive coding on this page, click {fa}`rocket` --> {guilabel}`Live Code` on the top right corner of interactive page to start up a python-kernel in your browser!
:::

::::::::::{steps-start}

\nbsp;

::::::::::

:::::::::{step-start} Define the boundary conditions and solve the differential equations.

:::{question-no-input}

What are the boundary conditions?

---

=
- $w \left(0\right) = 0$
- $w \left(6\right) = 0$
- $\varphi \left(0\right) = 0$
- $\varphi \left(6\right) = 0$

---

:::::::::

```{code-cell}
:tags: [thebe-remove-input-init]

import sympy as sym
from IPython.display import display as ipy_display, Math

%config InlineBackend.figure_formats = ['svg']

def display(*objs):
    for obj in objs:
        if isinstance(obj, dict):
            lines = [f"{sym.latex(k)} &= {sym.latex(obj[k])}" for k in sorted(obj, key=lambda s: str(s))]
            ipy_display(Math(r"\begin{aligned}" + r"\\ ".join(lines) + r"\end{aligned}"))
        elif isinstance(obj, list) and obj and all(isinstance(item, sym.Basic) for item in obj):
            ipy_display(Math(sym.latex(obj)))
        else:
            ipy_display(obj)
```

`````{admonition-start} Exercise
:class: exercise

Determinate the integration constants.
`````

```{code-cell}
:tags: [thebe-remove-input-init]

import sympy as sym
from IPython.display import display as ipy_display, Math

%config InlineBackend.figure_formats = ['svg']

def display(*objs):
    for obj in objs:
        if isinstance(obj, dict):
            lines = [f"{sym.latex(k)} &= {sym.latex(obj[k])}" for k in sorted(obj, key=lambda s: str(s))]
            ipy_display(Math(r"\begin{aligned}" + r"\\ ".join(lines) + r"\end{aligned}"))
        elif isinstance(obj, list) and obj and all(isinstance(item, sym.Basic) for item in obj):
            ipy_display(Math(sym.latex(obj)))
        else:
            ipy_display(obj)
```

```{code-cell}
import sympy as sym
import matplotlib.pyplot as plt
import numpy as np
```

```{code-cell}
x, q = sym.symbols('x, q')
C_1, C_2, C_3, C_4 = sym.symbols('C_1 C_2 C_3 C_4')
```

```{code-cell}
q = q
V = sym.integrate(-q,x) + C_1
M = sym.integrate(V,x) + C_2
kappa = M / 20000
phi = sym.integrate(kappa,x) + C_3
w = sym.integrate(-phi,x) + C_4
display(w)
```

```{code-cell}
:tags: [skip-execution]

eq1 = sym.Eq( .subs(x, ), )
eq2 = sym.Eq( .subs(x, ), )
eq3 = sym.Eq( .subs(x, ), )
eq4 = sym.Eq( .subs(x, ), )
```

```{code-cell}
:tags: [skip-execution]

sol_linear = sym.solve([eq1, eq2, eq3, eq4], [C_1, C_2, C_3, C_4])
display(sol_linear)
```

````{question-short-answer-inline}
:variant: gaps
:showanswer:

---
M[3 \cdot q]
M[-3 \cdot q]
M[0]
M[0]
^^^
?
- $C_1 =$ {gap}
- $C_2 =$ {gap}
- $C_3 =$ {gap}
- $C_4 =$ {gap}
---

````

`````{admonition-end}
`````

`````{worked-out-solution-start}

Only the cell which sets the 4 boundary conditions needs to be adapted.

`````

```{code-cell}
:tags: [disable-execution-cell]

eq1 = sym.Eq(w.subs(x,0),0)
eq2 = sym.Eq(w.subs(x,6),0)
eq3 = sym.Eq(phi.subs(x,0),0)
eq4 = sym.Eq(phi.subs(x,6),0)
```

```{code-cell}
:tags: [disable-execution-cell]

sol_linear = sym.solve([eq1, eq2, eq3, eq4], [C_1, C_2, C_3, C_4])
display(sol_linear)
```

`````{worked-out-solution-end}
`````

`````{admonition-start} Exercise
:class: exercise

Determinate the bending moment distribution.
`````

```{code-cell}
:tags: [skip-execution]

display(w.subs(sol_linear))
display(M.subs(sol_linear))
```

````{question-short-answer-inline}
:showanswer:

The bending moment distribution is ($M \left( x \right)$ in $\rm{kNm}$ with $q$ in $\rm{kN/m}$ and $x$ in $\rm{m}$):
---
M[-\frac{1}{2} \cdot q \cdot x^2 + 3 \cdot q \cdot x - 3 \cdot q]
---

````
`````{admonition-end}
`````

% solution_start

`````{worked-out-solution-start}

Nothing needed to be adapted.

`````

```{code-cell}
:tags: [disable-execution-cell]

display(w.subs(sol_linear))
display(M.subs(sol_linear))
```

`````{worked-out-solution-end}
`````

% solution_end

So we now have our displacements and bendings moments for the linear case.

:::::::::{step-end}
:::::::::
:::::::::{step-start} Find for which load and displacement the bending moment reaches the plastic bending moment capacity somewhere in the structure.
:::::::::

To find where in the beam the bending moment reaches the plastic bending moment capacity first, we can plot the structure for an arbitrary load value. Since the bending moment is linear with respect to the load, the shape of the bending moment diagram will not change when we increase the load.

:::::::::{step-end}
:::::::::

::::::::::{steps-end}
::::::::::
