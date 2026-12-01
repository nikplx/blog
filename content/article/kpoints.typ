#import "/typ/packages/physica.typ": *
#import "/typ/templates/blog.typ": *
#import "../../templates/env.typ": url-base

#show: main.with(
  title: "Bloch's Theorem + Intro to K-Points",
  desc: [],
  date: "2026-11-10",
  tags: (
    blog-tags.electronic-structure,
  ),
)


= Translations and Bloch's Theorem

We want to explain here what k-points are and how one can use the translational symmetry of a given Hamiltonian. A good starting point is thinking about an infinite one-dimensional line of hydrogen atoms with one orbital per site. @1dline depicts such a chain. We assume that this line is infinite in both directions and define a lattice translation operator
$
hat(T)_a Psi(x) = Psi(x+a)
$
 
Without a deep dive, we *assume that our Hamiltonian is invariant under translation*. While this assumption holds for our model system, it does not hold for solid-state systems in general (think of amorphous materials or randomly doped crystals). With our assumption we find that the Hamiltonian must commute with this translation operator

$
hat(T)_a hat(H)  Psi(x) = hat(H) hat(T)_a Psi(x) => [hat(T)_a, hat(H)] = hat(T)_a hat(H) - hat(H) hat(T)_a = 0
$

#figure(image("../../public/images/kpoints/1dline.png"))<1dline>

When we have two commuting operators it is known that there must be a basis both operators share as an eigenbasis, i.e. in which both operators become diagonal   
#math-aside([(Details)])[
  Taken from #link("https://phys.libretexts.org/Bookshelves/Quantum_Mechanics/Advanced_Quantum_Mechanics_(Kok)/11%3A_Noncommuting_Operators_and_Uncertainty/11.1%3A_Eigenstates_and_Commuting_Operators")[here]:

  Given two commuting operators with eigenstates 
  $
  hat(A) bold(x) = a bold(x) \
  hat(B) bold(x) = b bold(x)
  $

  if we let both operators act on a state
  $
  hat(A) (hat(B) bold(x)) = hat(B) hat(A) bold(x) = a (hat(B) bold(x))
  $

  so we can see that if $hat(B) bold(x) != 0$, it must be an eigenstate of $hat(A)$ associated with the eigenvalue $a$. For non-degenerate eigenvalues the eigenvector can only differ by a constant factor $b$ (i.e. $a (hat(B) bold(x)) = a (b bold(x))$). For degenerate eigenstates we can diagonalize $hat(B)$ within the degenerate subspace.
].

We can therefore choose an eigenbasis in which our lattice translation operator and the Hamiltonian will become diagonal. This is a really important point as this means that *if we shift our perspective to center on another site, we will measure the same energies.* 

Let $ket(Psi)$ be an eigenstate of $hat(H)$ with energy $epsilon$. Because $hat(T)_a$ and $hat(H)$ commute,
$
hat(H) (hat(T)_a ket(Psi)) = hat(T)_a hat(H) ket(Psi) = epsilon (hat(T)_a ket(Psi)),
$
so the translated state is again an eigenstate with the *same* energy. If $epsilon$ is non-degenerate, the translated state can only be a multiple of the original one,
$
hat(T)_a ket(Psi) = lambda ket(Psi).
$
If $epsilon$ is degenerate (in our chain $epsilon(k) = epsilon(-k)$), $hat(T)_a$ maps the degenerate subspace onto itself, and we can *choose* the basis of that subspace such that the same relation holds.

Translating $n$ times gives
$
Psi(x + n a) = lambda^n Psi(x).
$
For $abs(lambda) > 1$ the state would blow up for $n -> +infinity$, for $abs(lambda) < 1$ for $n -> -infinity$. A bulk state therefore needs $abs(lambda) = 1$, i.e. $lambda = e^(i theta)$. Since successive translations multiply the factors, the phase *adds up*: after $n$ cells it is $n theta$. Calling the phase per unit length $k := theta \/ a$ gives
$
Psi(x + n a) = e^(i n theta) Psi(x) = e^(i k n a) Psi(x).
$

@phaseangle illustrates this phase rotation of $k = theta\/a$ with one arrow per site. The density $abs(Psi(x))^2$ is depicted as a Gaussian that remains unchanged when translating from site to site.

This is #link("https://en.wikipedia.org/wiki/Bloch%27s_theorem")[Bloch's theorem] which is usually stated as
$
psi (x) = e^(i bold(k) x) u(x)
$

with $u(x + a) = u(x)$.

#figure(image("../../public/images/kpoints/phaseangle.png"), caption: [])<phaseangle>

On our infinite line, $k$ is a continuous value which defines a kind of sinusoidal envelope (blue dotted line in @ksweep). Choosing $k=0$ implies no change in phase while positive and negative values imply going "left" or "right" on the unit circle of the phase. Note that while there exist infinitely many $k$ values and while $k$ is not bounded, values differing by $(2 pi)/a$ give identical arrows on every site. Turning by more than 180° in one direction is the same as turning by less than 180° in the other, so all distinct states are covered by  $k a in (-pi, pi]$. This intervall is called the *first Brillouine Zone*.

#figure(image("../../public/images/kpoints/ksweep.gif"), caption: [
  Sweep through $k a in (-pi, pi]$ showing the real part of the phase factor. Read it as a side view of @phaseangle.
])<ksweep>

= Born-von Karman Boundary Conditions and Hückel Theory

The continuous nature of $k$ in the infinite crystal implies that a sum over all states would require infinitely many $k$ values which is usually not great for computations. A natural approximation therefore is to sample the $k$ space. We can achieve this by only using values of $k$ that make the arrow "wrap around" to its starting point on the unit circle after an integer number of translations $N$. This requirement can be written as

$
Psi(x + N_k a) = Psi(x).
$

With this assumption it is possible to model our infinite line as a circle in which we just find our initial site again after the phase "wraps around". If we define a finite $N_k$ we set an amount of "cells" (in our picture a cell only holds our one site) as well as the longest allowed wavelength of the envelope (see @ksweep blue dotted line). When we restrict ourselves in this way with $N_k =8$ we gain exactly $8$ ways in which our angle can vary so that it arrives back at $n=0$. This is depicted in @bvkboundaries where after $N_k = 8$ translations the phase arrives back at 0. Note that @bvkboundaries should not be interpreted in a way that bends our 1D line in any way. It is just meant metaphorically in a way that after $N_k$ translations we find ourselves back where we started.

#figure(image("../../public/images/kpoints/bvkboundaries.png"), caption: [
  Infinite hydrogen chain modelled with Born-von Karman boundary conditions where the phase wraps around after $N_k=8$ translations.
])<bvkboundaries>

#side-by-side[
  #figure(image("../../public/images/kpoints/h8mo.png"), caption:[Hückel $H_8$ energy ladder. Each level's $k a$ value and degeneracy matches the corresponding ring state in @bvkboundaries. ])<h8mo>
][
  @bvkboundaries suspiciously looks just like an $H_8$ ring modelled in #link(" https://en.wikipedia.org/wiki/H%C3%BCckel_method")[Hückel Theory]. In this approximate tight binding / nearest neighbor method we model only the interactions between neighboring orbitals as well as their self interaction and assume the neighbor overlap to be zero. Note that this Hückel method would predict a set of discrete Molecular Orbitals with energetic degeneracies between the $k$ and $-k$ cases, as shown in @h8mo. In the figure $alpha$ and $beta$ denote the self interaction and interaction with a neighbor respectively. Keep this in mind as it will be important to know that even in seemingly infinite systems we see *multiple* discrete orbitals labelled by $k$ for *only one basis function*!
  
  This outcome also nicely underlines the observations about commuting operators we made in the math aside: In cases where eigenstates of one operator (here $hat(H)$) are degenerate, we can use the eigenvalues of the other operator to label them. In our case we can clearly see that energetically degenerate solutions have different $k$ labels.

  In this way we have now drawn a sample of size $8$ from the first Brillouine Zone $k a in (-pi, pi]$. But what happens if we make our sample bigger?
  
  ]

  = Energy Bands
  If we now increase the size of our Born-von Karman cell, we will add new K-Points that sample the Brillouine Zone. In turn we will add new discrete energy levels to your MO schema from @h8mo. In the limit of $N_K -> infinity$ we will also approach our real (infinitely large) target system i.e. our original hydrogen chain. 
  An animated version of this can be found in @bandstruct where we can see that the discrete energy levels of the orbital form a continuous band in the thermodynamic limit. This is called an *energy band*. If we were to add more orbitals to our primitive unit cell (which we will do later) we would find one continuous band for each of our orbitals.

  #figure(image("../../public/images/kpoints/bandstruct.gif"))<bandstruct>

  = Higher Dimensions

  As our target system is usually three dimensional and can not be modeled in a neat line, we need to add more dimensions. For this it is helpful to make a quick stop in *two dimensions* first and examine what becomes of our $k$ vectors. First we should name directions. We will adopt convention of numbering them, so $bold(a)$ from before now becomes the tuple $(bold(k) bold(a)_1, bold(k) bold(a)_2)$. Our $k$ will now be a tuple of "angle per step along $bold(a)_n$" measurements. If we now imagine the trivial case of $k a = (0, 0)$, the phase will not rotate over our infinite plane of hydrogen orbitals. If we now let one direction go to $pi$ [$bold(k) a = (pi, 0)$] we will see the phase change by $180 degree$ for every translation (see right panel in @brillouinewalk).
  
  The behavior of our wavepattern is thereby fully characterized by the vector $bold(k)$ which points perpendicular to the wavefronts and determines the "width" of a given wavefront by its magnitude. Here, $bold(k)$ labels the phase advance per lattice translation, exactly like a #link("https://en.wikipedia.org/wiki/Wave_vector")[wave vector] and $hbar bold(k)$ is the crystal momentum. Crystal momentum should not be confused with the expectation value of the momentum operator $hat(p)$. 
  
  If we now want to look at the resulting energy bands, we are in a pickle. The energy bands of our 1D system did fit neatly in a 2D plot, we would now have to handle a 3D plot with curved surfaces that form our energy levels. Adding a third spatial dimension would make it even worse (a plot with 3D objects that intersect in complex ways would be horrible). 
  
  For this reason we will now adopt a hierarchy and naming scheme for our K-points. First, let's carry over our $N_k=8$ Born-von Karman cell from before. We now need to define the number of K-Points we include in our sample in two directions. We will therefore produce a mesh of $cal(M)_k = (8, 8)$ so $N_k = 8 times 8 = 64$ points. 

  #figure(image("../../public/images/kpoints/brillouinewalk.gif"), caption: [
  A walk through $Gamma -> X -> M -> Gamma$ through an $8 times 8$ $Gamma$-centered k-mesh for a two dimensional grid of hydrogen orbitals. The graphic depicts the first Brillouine zone in reciprocal space with all K-points in our Born-von Karman cell (left) as well as the real space phase of a given $bold(k)$ (only the real part) on the real space grid (right).
  ])<brillouinewalk>

  We now start by naming $bold(k) a = (0, 0)$ the $Gamma$ point. This point is usually included in our k-mesh. The pack displayed in @brillouinewalk is $Gamma$-centered (i.e. $Gamma$ is the middle point). Note that K-point meshes do not need to be regular or $Gamma$-centered. We continue by naming so called *high symmetry points*. In our case these points are $bold(k) a = (pi, 0)$ which we call $X$ and $bold(k) a = (pi, pi)$ which we call $M$. In solid-state physics band diagrams are usually not displayed over the full space of $bold(k)$ (we already pointed out why this is difficult). Instead, a *band path* is used which means that just like @brillouinewalk shows we "walk" through our high-symmetry points and plot the energies that occur along this "walk". For our example system the resulting band plot (which now fits neatly in two dimensions) is plotted in @2dbandpath.

  #figure(image("../../public/images/kpoints/2dbandpath.png"), caption: [
    Energy band for a single hydrogen orbital in an infinite 2D grid computed using a tight binding model.
  ])<2dbandpath>

  While this approach does neglect most of the points in our mesh, it still provides valuable insight into the band structure of our system. For example our walk showed an energy minimum occurring at $Gamma$ i.e. $bold(k) a = (0,0)$ as well as a maximum at $M$ i.e. $bold(k) a = (pi, pi)$. We also discovered a saddle point at $X$ i.e. $bold(k) a = (pi, 0)$. Of course our energies here are not the real values for a hydrogen grid. Since we derived it from a tight-binding or Hückel like model we neglected many important effects like electron correlation, overlap, and long range effects that would change the results if we were to build the system experimentally.