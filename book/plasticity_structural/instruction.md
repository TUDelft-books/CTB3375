# Instruction

Up until now, we have been analysing the behaviour of beams on a structural level always for the linear case: we assume that if the load is doubled, all internal forces and displacements will also be doubled. However, this is not the case if we include plasticity: if the load is doubled we might exceed the elastic regime of parts of the structure. Consequently, the internal forces and displacements might not be doubled but there's a more complex relation.

In this chapter we'll investigate how to analyse bilinear plasticity on a structural level for beams. Therefore, we'll make use of the differential equations and assume a bilinear moment-curvature relation with a plastic bending moment capacity $M_{\rm{pl}}$:

::::{grid-center}
:::{grid-item-card} Linear $M-\kappa$
:columns: auto

```{figure} ./instruction/linear.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
:::

:::{grid-item-card} Bilinear $M-\kappa$
:columns: auto

```{figure} ./instruction/bilinear.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
:::
::::

:::{note}
In *CTB1310 Constructiemechanica 2* you have learned how to analyse beams on a structural level using the differential equations, and you learned how to use SymPy to solve the equations. Please refer to the [material of that course](https://oit.tudelft.nl/CTB1310/2025/sympy/instructie.html) to refresh your memory on how to use SymPy.

SymPy has been introduced in *Constructiemechanica 2* and *3* since 2025/2026. Before that, you've learned how to solve the differential equations by using Maple in *CTB2210 Constructiemechanica 3*. The approach in Maple and Sympy is very similar, but the syntax is different.
:::

As a short reminder, the differential equations for a beam are:

$$
\begin{align*}
\cfrac{dV\left(x\right)}{dx} &= -q_z \left(x\right) \\
\cfrac{dM\left(x\right)}{dx} &= V\left(x\right) \\
M\left(x\right) &= EI\left(x\right) \cdot \kappa\left(x\right) \\
\cfrac{d\varphi\left(x\right)}{dx} &= \kappa\left(x\right) \\
\cfrac{dw\left(x\right)}{dx} &= - \varphi\left(x\right)
\end{align*}
$$

Which won't change in the case of bilinear plasticity. However, we'll limit the value of the bending moment to the plastic bending moment capacity $M_{\rm{pl}}$. At that point, we'll allow the curvature to increase indefinitely, which is visible as a kink in the deformed structure:

::::::{grid-center} 1 2 2 2
:::::{grid-item-card} $M < M_{\rm{pl}}$
:columns: 12 6 6 6

::::{grid-center}

:::{grid-item}
:columns: auto

For a structure loaded below the plastic bending moment capacity, the curvature is deforming smoothly.

```{figure} ./instruction/linear_1.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
:::

:::{grid-item}
:columns: auto

At no point along the beam does the bending moment exceed the plastic bending moment capacity:

```{figure} ./instruction/linear_2.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
:::

:::{grid-item}
:columns: auto

And the curvature has a one-to-one relation with the bending moment:

```{figure} ./instruction/linear_3.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
:::

::::
:::::

:::::{grid-item-card} $M = M_{\rm{pl}}$
:columns: 12 6 6 6

::::{grid-center}
:::{grid-item}
:columns: auto

Now that the bending moment reaches the plastic bending moment capacity, the deformation of the structure is no longer smooth, but a kink appears in the deformed structure.

```{figure} ./instruction/bilinear_1.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
:::

:::{grid-item}
:columns: auto

While the bending moment cannot exceed the plastic bending moment capacity:

```{figure} ./instruction/bilinear_2.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

:::

:::{grid-item}
:columns: auto

The curvature now doesn't have a one-to-one relation with the bending moment anymore, but can grow indefinitely where $M = M_{\rm{pl}}$:

```{figure} ./instruction/bilinear_3.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

:::

::::

:::::
::::::

To model the behaviour after the bending moment reaches the plastic bending moment capacity, we need to change the boundary / interface condition to reflect that the bending moment at that point is equal to the plastic bending moment capacity. At the same time, the kink can be modelled by adding a *plastic hinge* to the structure, thus removing the condition on a fixed or continuous slope at that point:

::::::{grid-center} 1 2 2 2
:::::{grid-item-card} $M < M_{\rm{pl}}$
:columns: 12 6 6 6

```{figure-start} ./instruction/linear_1.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
- $w_{\rm{left}} = 0$
- $\varphi_{\rm{right}} = 0$
- $M_{\rm{left}} = ?$
```{figure-end}
```

:::::
:::::{grid-item-card} $M = M_{\rm{pl}}$
:columns: 12 6 6 6

```{figure-start} ./instruction/bilinear_1_1.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```
- $w_{\rm{left}} = 0$
- $\cancel{\varphi_{\rm{right}} = 0}$
- $M_{\rm{left}} = M_{\rm{pl}}$
```{figure-end}
```

:::::
::::::

We can solve the differential equations with these new boundary conditions as soon as the bending moment reaches the plastic bending moment capacity. So, we need an incremental approach to solve the differential equations, where we increase the load step by step and check if the bending moment exceeds the plastic bending moment capacity. If it does, we change the boundary conditions and continue solving the differential equations.

If we want to analyse the full behaviour of the structure we can increase the load until the addition of the plastic hinges leads to a mechanism. This is the point where the structure can no longer carry any additional load and will collapse:

::::::{grid-center}
:::::{grid-item-card}
:columns: auto

The next plastic hinge:

```{figure} ./instruction/bilinear_1_2.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

Leads to a mechanism:

```{figure} ./instruction/mechanism.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

:::::
::::::

This behaviour is often shown in a load-displacement curve, where the load is plotted against the displacement at a certain point of the structure. For bilinear plastic behaviour, this curve will be piecewise linear:

```{figure} ./instruction/q-w.svg
:source: https://github.com/Structural-Mechanics-CEG/mechanics-figures-source/tree/main/incremental
```

This proces can be summarised in the following steps:

:::{steps-list}

1. Define the boundary conditions and solve the differential equations.
2. Find for which load and displacement the bending moment reaches the plastic bending moment capacity somewhere in the structure.
3. Add a plastic hinge at that point / update the boundary conditions
4. Repeat steps 1 to 3 until the structure becomes a mechanism.

:::