---
layout: page
title: Research
permalink: /research/
nav: true
nav_order: 1
_styles: |
  .post article > h3 {
    font-size: 1.3rem;
    line-height: 1.4;
    margin-top: 1.6rem;
    margin-bottom: 0.6rem;
  }
---

My research develops mathematical foundations for deep learning and reinforcement learning.

<div id="learning-and-generalization"></div>

## Optimization theory for deep learning

<div id="geometry-and-optimization"></div>

### Geometry-aware optimization

Gauss–Newton methods, Riemannian geometry, adaptive damping, and stochastic optimization and generalization bounds.

- [Geometric Convergence of Gauss–Newton for Neural Networks: Riemannian Geometry and Adaptive Damping](https://proceedings.mlr.press/v306/cayci26a.html)
- [Non-Asymptotic Generalization and Optimization Bounds for Stochastic Gauss–Newton in Deep Neural Networks](https://proceedings.mlr.press/v300/cayci26a.html)

### Optimization for sequence models

- [Convergence of Gradient Descent for Recurrent Neural Networks](https://doi.org/10.1137/24M1642500)
- [Finite-Time Analysis of Gradient Descent for Shallow Transformers](https://proceedings.mlr.press/v300/arda26a.html)

### In-context learning

- [A Comparative Analysis of Attention versus State-Space Models for In-Context Learning](https://arxiv.org/abs/2609.32341) — ICLR 2026

<div id="reinforcement-learning"></div>

## Policy optimization for MDPs and mean-field games

### Natural policy gradient methods

Entropy regularization, Fisher–Rao geometry, and linear and neural function approximation.

- [Convergence of Entropy-Regularized Natural Policy Gradient with Linear Function Approximation](https://doi.org/10.1137/22M1540156)
- [Optimal Rates of Convergence for Entropy Regularization in Discounted Markov Decision Processes](https://doi.org/10.1093/imaiai/iaaf034)
- [Fisher–Rao Gradient Flows of Linear Programs and State-Action Natural Policy Gradients](https://doi.org/10.1137/24M1653422)
- [Finite-Time Analysis of Entropy-Regularized Neural Natural Actor-Critic Algorithm](https://openreview.net/forum?id=BkEqk7pS1I)

### Temporal-difference learning with function approximation

- [Sample Complexity and Overparameterization Bounds for Temporal-Difference Learning with Neural Network Approximation](https://doi.org/10.1109/TAC.2023.3234234)
- [Provably Robust Temporal Difference Learning for Heavy-Tailed Rewards](https://papers.neurips.cc/paper_files/paper/2023/hash/516ca2e9e7bffbb4027a25d9f8838bc9-Abstract-Conference.html)

### Learning in mean-field games

- [Policy Mirror Ascent for Efficient and Independent Learning in Mean Field Games](https://proceedings.mlr.press/v202/yardim23a.html)
- [A Variational Inequality Approach to Independent Learning in Static Mean-Field Games](https://doi.org/10.1145/3731553)

## Reinforcement learning for POMDPs

### Policy optimization with memory for POMDPs

Recurrent neural networks and finite-state controllers.

- [Finite-Time Analysis of Natural Actor-Critic for POMDPs](https://doi.org/10.1137/23M1587683)
- [Recurrent Natural Policy Gradient for POMDPs](https://openreview.net/forum?id=6G01e0vgIf)

### Preference-based learning with inexact dynamics for Partially Observable RLHF

- [Preference-Based Reward Learning under Partial Observability with Inexact Dynamics](https://arxiv.org/abs/2606.30271) — manuscript under review

[Browse publications →]({{ '/publications/' | relative_url }})
