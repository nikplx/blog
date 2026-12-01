#import "/typ/templates/blog.typ": *
#import "/typ/packages/physica.typ": *

#show: main.with(
  title: "Periodic Coulomb Interaction",
  desc: [],
  date: "2026-11-10",
  tags: (
    blog-tags.electronic-structure,
    blog-tags.tensor-decomposition,
  ),
)

= Periodic Coulomb Interactions

== What is the Coulomb force?

Coulombs force law tells us that for two charges $1$ and $2$ their electrostatic force is determined by 

$ 
abs(bold(F)) = (q_1 q_2)/norm(bold(r)_1 - bold(r)_2)^2
$

where $R$ is the distance. This function is singular at $R=0$ and is non-local. This means that we will need all possible combinations of spatial points (if we were to discretize $bold(r)$ using a grid). Also, as was shown in a previous post, in 3D space the sum of contributions one charge experiences from interacting with its neighbors diverges with $R$. We therefore can not cleanly truncate the Coulomb interaction as the tail of the sum (if we keep adding interactions with new "shells" around our reference charge) is the dominant part.

A possible way to isolate this divergence is by evaluating the Coulomb interaction in *reciprocal space*. For this we consider the potential (i.e. the line integral of the force) 
$
v(bold(r)) = -integral_infinity^r 1/r'^2 dif r'  = 1/abs(bold(r))
$

we now use Poisson's equation relating an electrostatic potential to the charge density it is created which for a unit charge takes the form

$
- laplacian v(bold(r)) = 4 pi delta(bold(r)).
$

This formula tells us that the presence of unit charges modeled by delta functions leads to a potential that is the superposition of their constituent potentials. Finding the shape of our potential therefore amounts to finding solutions to Poisson's equation.

#figure(image("/public/images/reciprocal-space-coulomb/coulomb_potential.png"))


== Interlude: The Divergence Theorem

Imagine an incompressible fluid with sources and drains. Properties of such a system can be visualizes with vector fields. An interesting operator over such fields is the divergence $nabla dot bold(F)$ which tells how much the fluid at a given point is tending towards a sink or away from a source. This divergence is visualized in @divergence_theorem which shows a representation of the divergence created by a point source. 

For such a system the #link("https://en.wikipedia.org/wiki/Divergence_theorem")[*Divergence Theorem*] tells us that 
$
integral_V (nabla dot bold(F)) dif V = integral.cont_(partial V) bold(F) dot dif bold(S)
$

the integral of the fields divergence over a given volume is equal to the net flow of the field through the curve enclosing the volume.

#figure(image("../../public/images/reciprocal-space-coulomb/divergence_theorem.png"))<divergence_theorem>

== Periodic Poisson

To adapt to periodic systems we need to modify the Poisson equation so our potential $v$ becomes periodic $v_"per"$
$
- laplacian v_"per" (bold(r)) dif V = 4 pi delta_"per" (bold(r)) dif V.
$

Integrating over our unit cell gives

$
- integral.cont_(partial "cell") nabla v_"per" (bold(r)) dif bold(S) = 4 pi integral_"cell" delta_"per" (bold(r)) dif V
$
which by the Divergence Theorem we can relate to a surface integral over the boundary of our unit cell where the surface $bold(S)$ marks the cell boundary. If we now examine the Left-Hand side more closely we can see that if we have a point charge in a unit cell interacting with its images in the neighboring cells the overall flow across the unit cell surface must cancel, as there is always the same amount flowing out on one side as is flowing in from the opposite side. This is sketched out in @unit_cell_net_flow
for a reference unit cell (the center one). We therefore see that 

$
integral.cont_"cell" v_"per" (bold(r)) dif bold(S) = 0
$

a periodic system must be charge neutral, i.e. all charges fully cancel each other out.

#figure(image("../../public/images/reciprocal-space-coulomb/unit_cell_net_flow.png"))<unit_cell_net_flow>


Examining the Right-Hand side we can simplify the integral part by using the property that the Dirac-Detla distributions integral evaluates to $1$ to see that the integral is basically "counting" the number of point charges in our system. This tells us that a point charge in our cell will add a constant to our potential. If we assume one point charge the whole expression simplifies

$
4 pi integral_"cell" delta_"per" (bold(r)) dif V = 4 pi
$


so we end up with 

$
0 = 4 pi
$

which *is a contradiction!* This is also obvious when considering that we found that our system overall needs to be charge neutral but a point charge in a cell will add a constant amount of potential. The Poisson equation in this form therefore has no solutions for a periodic system.


== Uniform Backgrounds

A trick can be employed to deal with this contradiction. If we assume that there is a uniformly distributed charge background that just strong enough to cancel our cells charge (the RHS of our equation) the overall system becomes charge neutral. Such a uniform background will act like a constant that we subtract from our potential. 

Staying in our 1 unit charge per cell picture @uniform_background shows that subtracting a factor of $1/Omega$ where $Omega$ is the cell volume (pictured here in 1D) moves the function in a way that the integral fully cancels for a given cell.

#figure(image("../../public/images/reciprocal-space-coulomb/uniform_background.png"))<uniform_background>

Now we can express the Poisson equation with the uniform background 

$
- laplacian v_"per" (bold(r)) = 4 pi [delta_"per" (bold(r)) - 1/Omega] \
$

in reciprocal space by expanding $v_"per"$ and $delta_"per"$ in their Fourier components 

$
- laplacian [1/Omega sum_(bold(G)) v_bold(G) e^(i bold(G) dot bold(r))] = 4 pi  [1/Omega sum_bold(G) e^(i bold(G) dot bold(r)) - 1/Omega].
$

We can see that in the sub expression 
$
1/Omega sum_bold(G) e^(i bold(G) dot bold(r)) - 1/Omega = 1/Omega e^(i 0 bold(r)) + 1/Omega sum_(bold(G) > 0) e^(i bold(G) dot bold(r)) - 1/Omega = cancel(1/Omega dot 1) + 1/Omega sum_(bold(G) != 0) e^(i bold(G) dot bold(r)) - cancel(1/Omega)
$

our uniform charge background neatly cancelles the $bold(G)=0$ case which represents the constant part of the potential which leads to our integral divergence in real space and to a singularity in reciprocal space as it would require infinitely many fourier components to model a non-periodic constant.

Now with this simplified expression we can make progress towards the shape of our potential by letting the laplacian operate on the all $e^(i bold(G) bold(r))$ terms in our sum and using the derivatve properties of the exponential 

$
laplacian_bold(r) dot e^(i bold(G) bold(r))  = (i bold(G)) (i bold(G))  e^(i bold(G) bold(r)) = i^2 abs(bold(G))^2 e^(i bold(G) bold(r)) = - abs(bold(G))^2 e^(i bold(G) bold(r))
$


which we now plug into our Fourier transformed Poisson equation

$
- 1/Omega laplacian sum_(bold(G)) v_bold(G) e^(i bold(G) dot bold(r)) &= (4 pi)/Omega sum_(bold(G)!=0) e^(i bold(G) dot bold(r)) \
1/Omega sum_(bold(G)) abs(bold(G))^2 v_bold(G) e^(i bold(G) dot bold(r)) &= (4 pi)/Omega sum_(bold(G)!=0) e^(i bold(G) dot bold(r)) \
1/Omega sum_(bold(G)) abs(bold(G))^2 v_bold(G) e^(i bold(G) dot bold(r)) &= (4 pi)/Omega sum_(bold(G)!=0) e^(i bold(G) dot bold(r)) \
$

where we can now see $bold(G) = 0$ disappearing on the LHS due to $abs(bold(G))^2_(G=0) = 0$. This leads to 

$
1/Omega sum_(bold(G) != 0) abs(bold(G))^2 v_bold(G) e^(i bold(G) dot bold(r)) &= (4 pi)/Omega sum_(bold(G)!=0) e^(i bold(G) dot bold(r)) \
$

from which we can form a closed expression for our potential at $bold(G)$

$
v_bold(G) = (4 pi)/(abs(bold(G))^2) quad bold(G) != 0.
$

What this equation implies (although somewhat informal) is that features that have a high spatial frequency i.e. that oscillate quickly will add less to our potential than features that oscillate slowly. This is fairly intuitive after considering that we introduced our background that makes our cell charge neutral. While rapidly oscillating features will cancel fast, smooth oscillations will cancel much more slowly and will therefore contribute more to our overall potential. Different components and the corresponding potentials are displayed in @G_potential.

#figure(image("../../public/images/reciprocal-space-coulomb/G_potential.png"))<G_potential>
