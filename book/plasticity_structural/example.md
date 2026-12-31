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

# Example

+++

The following structure is investigated

```{figure-start} ./example/example.svg
:figclass: sticky-margin
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

- $M_{\rm{p}} = 100 \, \rm{kNm}$
- $EI = 20000 \, \rm{kNm}^2$
- Model for linear elasticity

```{figure-end}
```

Determine the $q_L-w_C$ diagram for the structure.

::::::::::{steps-start}

\nbsp;

::::::::::

:::::::::{step-start} Define the boundary conditions and solve the differential equations.

For this beam the distributed load equals:

$$ q_z \left(x\right) = \cfrac{q_{\rm{L}}}{5} \cdot x $$

And the boundary conditions for the linear elastic case are the following:

- $w \left(0\right) = 0$
- $w \left(5\right) = 0$
- $\varphi \left(0\right) = 0$
- $\varphi \left(5\right) = 0$

We'll setup all the equations and solve them using SymPy:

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

```{code-cell}
import sympy as sym
import matplotlib.pyplot as plt
import numpy as np
```

```{code-cell}
x, q_B = sym.symbols('x, q_B')
C_1, C_2, C_3, C_4 = sym.symbols('C_1 C_2 C_3 C_4')
```

```{code-cell}
q = q_B / 5 * x
V = sym.integrate(-q,x) + C_1
M = sym.integrate(V,x) + C_2
kappa = M / 20000
phi = sym.integrate(kappa,x) + C_3
w = sym.integrate(-phi,x) + C_4
display(w)
```

```{code-cell}
eq1 = sym.Eq(w.subs(x,0),0)
eq2 = sym.Eq(w.subs(x,5),0)
eq3 = sym.Eq(phi.subs(x,0),0)
eq4 = sym.Eq(phi.subs(x,5),0)
```

```{code-cell}
sol_linear = sym.solve([eq1, eq2, eq3, eq4], [C_1, C_2, C_3, C_4])
display(sol_linear)
```

```{code-cell}
display(w.subs(sol_linear))
display(M.subs(sol_linear))
```

So we now have our displacements and bendings moments for the linear case.

:::::::::{step-end}
:::::::::
:::::::::{step-start} Find for which load and displacement the bending moment reaches the plastic bending moment capacity somewhere in the structure.
:::::::::

To find where in the beam the bending moment reaches the plastic bending moment capacity first, we can plot the structure for an arbitrary load value. Since the bending moment is linear with respect to the load, the shape of the bending moment diagram will not change when we increase the load.

```{code-cell}
w_linear_def = sym.lambdify([x,q_B], w.subs(sol_linear))
M_linear_def = sym.lambdify([x,q_B], M.subs(sol_linear))
```

```{code-cell}
x_values = np.linspace(0, 5, 100)
w_linear_values = w_linear_def(x = x_values, q_B = 1)
M_linear_values = M_linear_def(x = x_values, q_B = 1)
```

:::{note}
The following hidden code is used to make the plots looks nicer, but is not relevant for the analysis of the structure:
:::

```{code-cell}
:tags: [remove-cell]

import sympy as sym
from IPython.display import display as ipy_display, Math
import matplotlib.pyplot as plt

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
:tags: [hide-input]

def plot(x_list, z_list, legend_list, ylabel):
    fig = plt.figure(figsize=(5, 2),facecolor='none')
    # z_list is a list of lists, where each inner list corresponds to a different curve to plot, and each inner list has the same length as x_list
    for i, z in enumerate(z_list):
        plt.plot(x_list,z, label=legend_list[i])
    plt.xlabel(r'$x \, \left(\rm{m}\right)$')
    plt.ylabel(ylabel)
    ax = plt.gca()
    ax.set_facecolor('none')
    ax.spines['right'].set_color('none')
    ax.spines['top'].set_color('none')
    ax.spines['bottom'].set_position('zero')
    ax.spines['left'].set_position('zero')
    ax.invert_yaxis()
    legend = ax.legend(loc='upper center', bbox_to_anchor=(0.5, -0.25))
    fig.canvas.draw()
    width, height = fig.get_size_inches()
    position = ax.get_position().frozen()
    # Add space below the axes without changing their size.
    extra_height = max(0, 0.15 - legend.get_window_extent().y0 / fig.dpi)
    fig.set_size_inches(width, height + extra_height)
    ax.set_position([
        position.x0,
        (position.y0 * height + extra_height) / (height + extra_height),
        position.width,
        position.height * height / (height + extra_height),
    ])

def plot2(w_list, q_list):
    plt.figure(facecolor='none')
    plt.plot(w_list,q_list)
    plt.xlabel(r'$w_C \, \left(\rm{m}\right)$')
    plt.ylabel(r'$q_L \, \left(\rm{kN/m}\right)$')
    plt.title(r'$q_L-w_C$ diagram')
    plt.gca().spines['right'].set_color('none')
    plt.gca().spines['top'].set_color('none')
    plt.gca().spines['bottom'].set_position('zero')
    plt.gca().spines['left'].set_position('zero')
```

```{code-cell}
:tags: [remove-cell]

from myst_nb import glue

%config InlineBackend.close_figures = False

def save_plots(*keys):
    figure_numbers = plt.get_fignums()
    if len(keys) != len(figure_numbers):
        raise ValueError(f"Expected {len(keys)} figures, found {len(figure_numbers)}.")
    for key, number in zip(keys, figure_numbers):
        fig = plt.figure(number)
        glue(key, fig, display=False)
        plt.close(fig)
```

```{code-cell}
:tags: [remove-output]

plot(x_values, [w_linear_values], ['q_B = 1'], 'w(x) (m)')
plot(x_values, [M_linear_values], ['q_B = 1'], 'M(x) (kNm)')
```

```{code-cell}
:tags: [remove-cell]

save_plots('elastic-displacement', 'elastic-moment')
```

:::::{grid-center} auto
::::{grid-item}
```{glued-figure} elastic-displacement
```
::::
::::{grid-item}
```{glued-figure} elastic-moment
```
::::
:::::

It can be seen that the maximum bending moment will occur at the right end of the beam. So we can find the load at which the bending moment reaches the plastic bending moment capacity by solving the following equation:

$$ M_{\rm{linear}} \left(5\right) = -100 $$

```{code-cell}
eq5 = sym.Eq(M.subs(sol_linear).subs(x,5), -100)
q_linear = sym.solve(eq5, q_B)[0]
display(q_linear)
```

Let's create a list of the loads and displacements to plot the $q_L-w_C$ diagram. We can directly input our first load value.

```{code-cell}
w_list = [0]
q_list = [0]
q_list.append(q_linear)
```

We can now plot the displacements and bending moments for this load value:

```{code-cell}
x_values = np.linspace(0, 5, 100)
w_linear_values = w_linear_def(x = x_values, q_B = q_linear)
M_linear_values = M_linear_def(x = x_values, q_B = q_linear)
```

```{code-cell}
:tags: [remove-output]

plot(x_values, [w_linear_values], ['Yielding B'], 'w(x) (m)')
plot(x_values, [M_linear_values], ['Yielding B'], 'M(x) (kNm)')
```

```{code-cell}
:tags: [remove-cell]

save_plots('first-yield-displacement', 'first-yield-moment')
```

:::::{grid-center} auto
::::{grid-item}
```{glued-figure} first-yield-displacement
```
::::
::::{grid-item}
```{glued-figure} first-yield-moment
```
::::
:::::

From this graph we can take the displacement at the center of the beam for our $q_L-w_C$ diagram:

```{code-cell}
w_C_linear = w.subs(sol_linear).subs(q_B, q_linear).subs(x,sym.nsimplify(2.5))
display(w_C_linear)
display(w_C_linear.evalf())
w_list.append(w_C_linear)
```

```{code-cell}
:tags: [remove-output]

plot2(w_list, q_list)
```

```{code-cell}
:tags: [remove-cell]

save_plots('load-displacement-first-yield')
```

```{glued-figure} load-displacement-first-yield
```

:::::::::{step-end}
:::::::::

:::::::::{step} Add a plastic hinge at that point / update the boundary conditions

Now we can continue the analysis by adding a plastic hinge at the right end of the beam.

```{figure-start} ./example/yield_B.svg
:figclass: sticky-margin
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

- $M_{\rm{p}} = 100 \, \rm{kNm}$
- $EI = 20000 \, \rm{kNm}^2$
- For $q_{\rm{B}} > 80 \rm{kN/m}$

```{figure-end}
```

:::::::::
:::::::::{step} Repeat steps 1 to 3 until the structure becomes a mechanism.

The structure is not yet a mechanism, so we can now repeat the steps 1 to 3.

:::::::::

::::::::::{steps-end}
::::::::::

::::::::::{steps-start}
\nbsp;
::::::::::

:::::::::{step-start} Define the boundary conditions and solve the differential equations.
:::::::::

The boundary conditions are now the following:

- $w \left(0\right) = 0$
- $w \left(5\right) = 0$
- $\varphi \left(0\right) = 0$
- $M \left(5\right) = -100$

Which can again be solved with SymPy:

```{code-cell}
eq1 = sym.Eq(w.subs(x,0),0)
eq2 = sym.Eq(w.subs(x,5),0)
eq3 = sym.Eq(phi.subs(x,0),0)
eq4 = sym.Eq(M.subs(x,5),-100)
```

```{code-cell}
sol_B_yield = sym.solve([eq1, eq2, eq3, eq4 ], [C_1, C_2, C_3, C_4])
display(sol_B_yield)
```

```{code-cell}
display(w.subs(sol_B_yield))
display(M.subs(sol_B_yield))
```

:::::::::{step-end}
:::::::::
:::::::::{step-start} Find for which load and displacement the bending moment reaches the plastic bending moment capacity somewhere in the structure.
:::::::::

Let's plot the displacements and bending moments for an arbitrary load value higher than the previous load where $\rm{B}$ started yielding. This allows us to see where the next plastic hinge will occur.

```{code-cell}
w_B_yield_def = sym.lambdify([x,q_B], w.subs(sol_B_yield))
M_B_yield_def = sym.lambdify([x,q_B], M.subs(sol_B_yield))
```

```{code-cell}
x_values = np.linspace(0, 5, 100)
w_B_yield_values = w_B_yield_def(x = x_values, q_B = q_linear*2)
M_B_yield_values = M_B_yield_def(x = x_values, q_B = q_linear*2)
```

```{code-cell}
:tags: [remove-output]

plot(x_values, [w_linear_values, w_B_yield_values], ['Yielding B', 'Extrapolating after yielding B'], ylabel='w(x) (m)')
plot(x_values, [M_linear_values, M_B_yield_values], ['Yielding B', 'Extrapolating after yielding B'], ylabel='M(x) (kNm)')
```

```{code-cell}
:tags: [remove-cell]

save_plots('after-first-yield-displacement', 'after-first-yield-moment')
```

:::::{grid-center} auto
::::{grid-item}
```{glued-figure} after-first-yield-displacement
```
::::
::::{grid-item}
```{glued-figure} after-first-yield-moment
```
::::
:::::

As can be seen from the bending moment diagram, there are two potential locations for the next plastic hinge to occur: at the left end of the beam and at $x \approx 3 \, \rm{m}$. We can check both to find out which one will yield first. To do so we can find the bending moments as a function of the load $q_{\rm{B}}$. For the point on the left we can just evaluate that from our expression for $M_{\rm{yielding \, B}}$.

```{code-cell}
max_moment_A = M.subs(sol_B_yield).subs(x,0)
display(max_moment_A)
```

For the other point we first need to find the location where the bending moment is maximum. This can be done by solving for the location where the shear force (derivate of the bending moment) is zero:

```{code-cell}
max_moment_AB_x = sym.solve(V.subs(sol_B_yield), x)
display(max_moment_AB_x)
```

We found two solution, the positive one is the location of the maximum bending moment:

```{code-cell}
max_moment_AB = M.subs(sol_B_yield).subs(x,max_moment_AB_x[1])
display(max_moment_AB)
```

Now we can compare for which value of $q_{\rm{B}}$ the bending moment at these two locations reaches the plastic bending moment capacity first:

```{code-cell}
eq6 = sym.Eq(max_moment_A, -100)
sol6 = sym.solve(eq6, q_B)
display(sol6)
display(sol6[0].evalf())
```

```{code-cell}
eq7 = sym.Eq(max_moment_AB, 100)
sol7 = sym.solve(eq7, q_B)
display(sol7)
display(sol7[0].evalf())
```

So the next plastic hinge will occur at the left end of the beam. We can add this to our list of loads and displacements:

```{code-cell}
q_B_yield = sol6[0]
q_list.append(q_B_yield)
```

And plot the corresponding displacements and bending moments:

```{code-cell}
w_B_yield_values = w_B_yield_def(x = x_values, q_B = q_B_yield)
M_B_yield_values = M_B_yield_def(x = x_values, q_B = q_B_yield)
```

```{code-cell}
:tags: [remove-output]

plot(x_values, [w_linear_values, w_B_yield_values], ['Yielding B', 'Yielding A and B'], ylabel='w(x)(m)')
plot(x_values, [M_linear_values, M_B_yield_values], ['Yielding B', 'Yielding A and B'], ylabel='M(x) (kNm)')
```

```{code-cell}
:tags: [remove-cell]

save_plots('second-yield-displacement', 'second-yield-moment')
```

:::::{grid-center} auto
::::{grid-item}
```{glued-figure} second-yield-displacement
```
::::
::::{grid-item}
```{glued-figure} second-yield-moment
```
::::
:::::

We can now obtain the displacement at the center of the beam for our $q_L-w_C$ diagram:

```{code-cell}
w_B_yield = w.subs(sol_B_yield).subs(q_B, q_B_yield).subs(x,sym.nsimplify(2.5))
display(w_B_yield)
display(w_B_yield.evalf())
w_list.append(w_B_yield)
```

```{code-cell}
:tags: [remove-output]

plot2(w_list, q_list)
```

```{code-cell}
:tags: [remove-cell]

save_plots('load-displacement-second-yield')
```

```{glued-figure} load-displacement-second-yield
```

:::::::::{step-end}
:::::::::

:::::::::{step} Add a plastic hinge at that point / update the boundary conditions

Now we can continue the analysis by adding a plastic hinge at the right end of the beam.

```{figure-start} ./example/yield_AB.svg
:figclass: sticky-margin
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

- $M_{\rm{p}} = 100 \, \rm{kNm}$
- $EI = 20000 \, \rm{kNm}^2$
- For $q_{\rm{B}} > 103 \rm{kN/m}$

```{figure-end}
```

:::::::::
:::::::::{step} Repeat steps 1 to 3 until the structure becomes a mechanism.

The structure is not yet a mechanism, so we can now repeat the steps 1 to 3.

:::::::::

::::::::::{steps-end}
::::::::::

::::::::::{steps-start}
\nbsp;
::::::::::

:::::::::{step-start} Define the boundary conditions and solve the differential equations.
:::::::::

The boundary conditions are now the following:

- $w \left(0\right) = 0$
- $w \left(5\right) = 0$
- $M \left(0\right) = -100$
- $M \left(5\right) = -100$

Which can again be solved with SymPy:

```{code-cell}
eq1 = sym.Eq(w.subs(x,0),0)
eq2 = sym.Eq(w.subs(x,5),0)
eq3 = sym.Eq(M.subs(x,0),-100)
eq4 = sym.Eq(M.subs(x,5),-100)
```

```{code-cell}
sol_AB_yield = sym.solve([eq1, eq2, eq3, eq4 ], [C_1, C_2, C_3, C_4])
display(sol_AB_yield)
```

```{code-cell}
display(w.subs(sol_AB_yield))
display(M.subs(sol_AB_yield))
```

:::::::::{step-end}
:::::::::
:::::::::{step-start} Find for which load and displacement the bending moment reaches the plastic bending moment capacity somewhere in the structure.
:::::::::

Let's plot the displacements and bending moments for an arbitrary load value higher than the previous load where $\rm{A}$ started yielding. This allows us to see where the next plastic hinge will occur.

```{code-cell}
w_AB_yield_def = sym.lambdify([x,q_B], w.subs(sol_AB_yield))
M_AB_yield_def = sym.lambdify([x,q_B], M.subs(sol_AB_yield))
```

```{code-cell}
x_values = np.linspace(0, 5, 100)
w_AB_yield_values = w_AB_yield_def(x = x_values, q_B = q_B_yield*2)
M_AB_yield_values = M_AB_yield_def(x = x_values, q_B = q_B_yield*2)
```

```{code-cell}
:tags: [remove-output]

plot(x_values, [w_linear_values, w_B_yield_values,w_AB_yield_values], ['Yielding B', 'Yielding A and B', 'Extrapolating after yielding A and B'], ylabel='w(x) (m)')
plot(x_values, [M_linear_values, M_B_yield_values,M_AB_yield_values], ['Yielding B', 'Yielding A and B', 'Extrapolating after yielding A and B'], ylabel='M(x) (kNm)')
```

```{code-cell}
:tags: [remove-cell]

save_plots('after-second-yield-displacement', 'after-second-yield-moment')
```

:::::{grid-center} auto
::::{grid-item}
```{glued-figure} after-second-yield-displacement
```
::::
::::{grid-item}
```{glued-figure} after-second-yield-moment
```
::::
:::::

So the next plastic hinge will occur around $x \approx 2.9 \, \rm{m}$. We can find the exact location by solving for the location where the shear force (derivate of the bending moment) is zero:

```{code-cell}
max_moment_AB_x = sym.solve(V.subs(sol_AB_yield), x)
display(max_moment_AB_x)
display(max_moment_AB_x[0].evalf())
max_moment_AB = M.subs(sol_AB_yield).subs(x,max_moment_AB_x[1])
display(max_moment_AB)
```

Now we can find for which value of $q_{\rm{B}}$ the bending moment at this location reaches the plastic bending moment capacity:

```{code-cell}
eq8 = sym.Eq(max_moment_AB, 100)
sol8 = sym.solve(eq8, q_B)
display(sol8)
display(sol8[0].evalf())
```

```{code-cell}
q_ABx_yield = sol8[0]
q_list.append(q_ABx_yield)
```

And again plot the corresponding displacements and bending moments:

```{code-cell}
w_AB_values = w_AB_yield_def(x = x_values, q_B = q_ABx_yield)
M_AB_values = M_AB_yield_def(x = x_values, q_B = q_ABx_yield)
```

```{code-cell}
:tags: [remove-output]

plot(x_values, [w_linear_values, w_B_yield_values,w_AB_yield_values], ['Yielding B', 'Yielding A and B', 'Yielding A and B and 2.9 m'], ylabel='w(x)')
plot(x_values, [M_linear_values, M_B_yield_values,M_AB_values], ['Yielding B', 'Yielding A and B', 'Yielding A and B and 2.9 m'], ylabel='M(x)')
```

```{code-cell}
:tags: [remove-cell]

save_plots('third-yield-displacement', 'third-yield-moment')
```

:::::{grid-center} auto
::::{grid-item}
```{glued-figure} third-yield-displacement
```
::::
::::{grid-item}
```{glued-figure} third-yield-moment
```
::::
:::::

The displacement corresonding to this load can be added to our $q_L-w_C$ diagram:

```{code-cell}
w_ABx_yield = w.subs(sol_AB_yield).subs(q_B, q_ABx_yield).subs(x,sym.nsimplify(2.5))
display(w_ABx_yield)
display(w_ABx_yield.evalf())
w_list.append(w_ABx_yield)
```

```{code-cell}
:tags: [remove-output]

plot2(w_list, q_list)
```

```{code-cell}
:tags: [remove-cell]

save_plots('load-displacement-third-yield')
```

```{glued-figure} load-displacement-third-yield
```

:::::::::{step-end}
:::::::::

:::::::::{step} Add a plastic hinge at that point / update the boundary conditions

Now we can continue the analysis by adding a plastic hinge at $x \approx 2.9 \, \rm{m}$.

```{figure-start} ./example/yield_ABC.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

- $M_{\rm{p}} = 100 \, \rm{kNm}$
- $EI = 20000 \, \rm{kNm}^2$
- For $q_{\rm{B}} > 125 \rm{kN/m}$

```{figure-end}
```

:::::::::
:::::::::{step-start} Repeat steps 1 to 3 until the structure becomes a mechanism.
:::::::::

The structure is now a mechanism, so we can stop the analysis here. The final $q_L-w_C$ diagram is shown below. An arbitrary value for $w_{\rm{C}}$ is chosen, but it will continue to the right inifitely as the structure is a mechanism and can no longer carry any additional load.

```{code-cell}
q_list.append(q_ABx_yield)
w_list.append(w_ABx_yield*2)
```

```{code-cell}
:tags: [remove-output]

plot2(w_list, q_list)
```

```{code-cell}
:tags: [remove-cell]

save_plots('load-displacement-mechanism')
```

```{glued-figure} load-displacement-mechanism
```

:::::::::{step-end}
:::::::::
::::::::::{steps-end}
::::::::::
