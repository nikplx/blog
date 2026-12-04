
#import "/typ/templates/blog.typ": *
#import "../../templates/env.typ": url-base
#import "/typ/packages/physica.typ": *

#set math.equation(supplement: [Eq.], numbering: "(1)")

#show: main.with(
  title: "Two Electron Integrals in Periodic Systems",
  desc: [],
  date: "2026-11-11",
  tags: (
    blog-tags.electronic-structure,
  ),
)


Two Electron Integrals are one of the major sources of complexity within electronic structure calculations. Particularly the two electron repulsion integral tensor is a major headache:
$
(mu bold(k)_1, nu bold(k)_2|lambda bold(k)_3, sigma bold(k)_4) = integral.double Phi^*_(mu bold(k)_1) (bold(r)_1) Phi_(nu bold(k)_2) (bold(r)_1) 1/norm(bold(r)_1 - bold(r)_2) Phi^*_(lambda bold(k)_3) (bold(r)_2) Phi_(sigma bold(k)_4) (bold(r)_2) med dif bold(r)_1 dif bold(r)_2
$

As we can readily see from the formula, evaluating this would imply a lower bound of $cal(O)(N_"AO"^4 dot N_k^4)$ in both storage and computational complexity for any code using it in full with no additional optimizations. Not only that but we also shown in previous posts that the integral diverges for infinite structures in three-dimensions if approaches naively. As this integral shows up in almost all ab-initio electronic structure methods, the problem becomes clear. There is a seemingly endless sea of methods that were proposed over the last 50 years in order to lower the complexity of handling this problematic integral. One could write many books about the topic. We will instead try to develop a taxonomy on which we can categorize different approaches. 

In order to start our investigation it is useful to take a step back and look at the ERI tensor in more depth. Firstly, it is usually helpful to move to a visual representation like a Feynman diagram displayed in @2electron.

#figure(image("../../public/images/periodic-df/2electron.png"))<2electron>

We can see that the interaction modeled by the ERI amounts to 
_"An electron at $bold(r)_1$ in state $mu$ with crystal momentum $k_1$ interacts with an electron at $bold(r)_2$ in state $lambda$. In the interaction a momentum $q$ is exchanged and the electrons get bumped to states $nu$ and $sigma$ with momenta $k_2$ and $k_4$ respectively."_

= Momentum Labels and Conservation Laws

Because the Coulomb interaction is translation invariant we know that momentum will be conserved by the interaction. Therefore we can see that 
$
bold(k)_2 - bold(k)_1 = bold(k)_3 - bold(k)_4 "mod" bold(G) quad bold(k)_2 - bold(k)_1 = bold(q) 
$<eq-conservation>

The momentum that is lost on one side must be equal to the momentum gained by the other side up to a reciprocal lattice vector. If adding momentum $bold(q)$ to a given $bold(k)$ would "push" $bold(k)+bold(q)$ out of out of the grid we find ourselves back at a momentum that is one of our k-points that just lies in a different "copy" of our grid that is shifted by $bold(G)$. Our k-mesh is a #link("https://en.wikipedia.org/wiki/Cyclic_group")[Cyclic Group] and therefore an addition always maps to another point in our grid possibly with a different "winding number". Image adding minutes on a 12-hour clock. You will always land on one of the 60 minutes marked on it but you might add some hours. 

The clock picture is especially useful if we encounter functions that depend only on the momentum exchange $bold(q) = bold(k)_m - bold(k)_n$. We can find that *we do not have to evaluate all $N_k^2$ transitions* between $bold(k)_m$ and $bold(k)_n$. Because our mesh forms a cyclic group there can every only be $N_k$ unique transitions. When adding a momentum to $bold(k)_n$ we can always be sure that we land back at one of our mesh point. Again imagine a clock: If someone asks you to find all combinations of minute-labels that are exactly 15 minutes apart, you would not need to compare all 60 minute labels with all the 60 labels. You would intuitively mark a 15 minute segment on the clock and slide it around doing 1 minute translations. You will find that you can do this exactly 60 times until you come back to the place where you started. You therefore know that there is only $60 = N_k$ unique pairs of $bold(k)_m$ and $bold(k)_n$ for the momentum transfer $bold(q) = 15$. This is visualized in @clocks_conservation (left panel).

And there is one more symmetry to exploit: Reversal of time. Until now we have gone right-around. Now if we go to the left instead, we add "negative momentum" and the clock image becomes uncannily good. This would correspond to the momentum $bold(q)$ going in the other direction in @2electron which we can only achieve by flipping the arrow of time. Given our cyclic group we can easily see that for each time increment (e.g. $+15$ minutes) is paired with another time increment that goes the other way around the clock ($-15$ minutes). Now it is easy to see that after we passed the 30 minute mark, every further translation is equal to going a small increment in the opposite direction i.e. translating by $40$ minutes is the same as translating by $-20$ minutes. Therefore, a sweep of half the cycle is enough as the other half is just the complex conjugate of the first half. So for any function that depends only on $bold(q)$, we can see that

$
f(-bold(q)) = (f(bold(q)))^*.
$

That means we do not even need $N_k$ points to uniquely describe all momentum transfers of size $bold(q)$ but only $cal(O)(N_k/2)$ -- it depends on the type of space one is in and how many points are their own reverse. A visualization can be found in @clocks_conservation (right panel).

#figure(image("../../public/images/periodic-df/clocks_conservation.gif"))<clocks_conservation>


But what implications arise for our ERI tensor which depends on 4 $bold(k)$ indices and not the momentum transfer? While naively we would expect our ERI tensor to require a 4-fold nested sum over all dimensions in $bold(k)$

$
(mu nu|lambda sigma) = sum_(bold(k)_1) sum_bold(k)_2 sum_bold(k)_3 sum_bold(k)_4 (mu bold(k)_1, nu bold(k)_2|lambda bold(k)_3, sigma bold(k)_4)
$

but from @eq-conservation we can learn that one of our momenta will be fully determined by the other three through our symmetry properties
$
bold(k)_4 eq.triple bold(k)_1 - bold(k)_2 + bold(k)_3
$

which means that our sum looses one of the nested sums and our complexity looses a factor of $N_k$ going to $cal(O)(N_"AO"^4 N_k^3)$ for handling the k-point ERI tensor. 

We can come to the same conclusion by describing our ERI but using only two momentum labels $bold(k)$ and $bold(k)'$ and one momentum transfer label $bold(q)$ such that it becomes
$
(mu bold(k), nu bold(k)+q | lambda bold(k)', sigma bold(k)'-q) = (mu nu bold(k)|lambda sigma bold(k)')^bold(q) = pbraket(rho^bold(q)_(mu nu bold(k)) (bold(r)_1),1/norm(bold(r)_12),rho^bold(-q)_(mu nu bold(k)') (bold(r)_2)).
$

where the co-density is defined as $rho^bold(q)_(mu nu bold(k)) (bold(r)_1) = Phi^(bold(k)_1)_mu (bold(r)_1) Phi^(bold(k)_2)_nu (bold(r)_1)$ with $bold(k)_2 - bold(k)_1 = bold(q)$. As there is only three labels now and we know that the amount of unique pairs with momentum transfer $bold(q)$ is in $cal(O)(N_k)$ the reduction to the overall $cal(O)(N_"AO"^4 dot N_K^3)$ complexity is also shown. 