/-
Copyright 2026 Jim W. Lai

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
-/

import Mathlib.Data.Set.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Logic.Basic

/-!
# Directional Pragmatics, Lossy Consensus Distillation, and Evidentiary Channels

**Author:** Jim W. Lai
**License:** Apache-2.0

## Overview

This module formalizes an epistemic-pragmatic architecture establishing that meaningful,
cooperative communication is structurally directional and anti-solipsistic. By unifying
Shannon-Weaver communication theory with Gricean pragmatics over time-indexed, fallibilist
epistemic states, it proves that a solitary, synchronous mind cannot serve as its own
audience or its own epistemic ground.

Even in solipsist-adjacent cases—such as internal monologue, diary-keeping, or autoregressive
Chain-of-Thought (CoT) reasoning—cooperation only succeeds by splitting the agent across time
and routing signals through an external physical or evidentiary channel toward a provisional
future decoder.

## Primary References

1. **Bhaskar, R. (1975).** *A Realist Theory of Science.* Leeds Books.
   (Grounds `AbsoluteReality` as the mind-independent intransitive dimension.)
2. **Dutta, S., Singh, J., Chakrabarti, S., & Chakraborty, T. (2024).**
   *How to think step-by-step: A mechanistic understanding of chain-of-thought reasoning.*
   arXiv:2402.18312.
   (Motivates `cot_requires_evidentiary_channel` as token-level externalization across steps.)
3. **Grice, H. P. (1975).** *Logic and Conversation.* In P. Cole & J. L. Morgan (Eds.),
   *Syntax and Semantics, Vol. 3: Speech Acts* (pp. 41–58). Academic Press.
   (Formalized in `CooperativePrinciple` and `RelativizedQuality`.)
4. **Langlais, P.-C., Chizhov, P., Arnett, C., et al. (2025/2026).**
   *Common Corpus: The Largest Collection of Ethical Data for LLM Pre-Training.*
   arXiv:2506.01732.
   (Provides the empirical model for provenance-tracked `ConsensusCorpus` and the
   noise-restoration vs. synthetic-rewriting threshold in `IsEvidentiaryChannel`.)
5. **Lewis, D. (1978).** *Truth in Fiction.* American Philosophical Quarterly, 15(1), 37–46.
   (Formalized in `ConsensusCorpus` and `DiscourseFrame.corpusIndexed`.)
6. **Longino, H. E. (1990).** *Science as Social Knowledge: Values and Objectivity in
   Scientific Inquiry.* Princeton University Press.
   (Motivates multi-agent quorum stabilization in `IsDistilledConsensus`.)
7. **Offenhuber, D. (2025).** *Synthetic Data and the Shifting Ground of Truth.*
   4S 2025 / arXiv:2509.13355.
   (Motivates `distillation_is_non_invertible` and the boundary between evidentiary recovery
   and mimetic/operational re-distillation.)
8. **Peirce, C. S. (1878).** *How to Make Our Ideas Clear.* Popular Science Monthly, 12, 286–302.
   (Grounds consensus reality as intersubjective convergence under fallibilism.)
9. **Shannon, C. E., & Weaver, W. (1949).** *The Mathematical Theory of Communication.*
   University of Illinois Press.
   (Formalized in `Channel`, `noise`, `persists`, and `decodingCapacity`.)
10. **Walton, K. L. (1990).** *Mimesis as Make-Believe: On the Foundations of the
    Representational Arts.* Harvard University Press.
    (Grounds real-world textual artifacts as props licensing fictional truths.)
-/

namespace DirectionalPragmatics

/-! ## 1. Primitive Types & Modal Indices -/

/-- Discrete temporal index representing emission and reception steps. -/
abbrev Time := Nat

/-- High-resolution, fine-grained states of mind-independent reality. -/
abbrev FineFact := Nat

/-- Linguistically encodable, finite-grain propositions. -/
abbrev CoarseProp := Nat

/-- Modal index distinguishing the empirical/social world (`0`) from corpus-indexed worlds. -/
abbrev WorldId := Nat

/-- Distinguished empirical/social world $w_0$. -/
def empiricalWorld : WorldId := 0

/-- A communicative agent characterized by an identity and a finite decoding capacity
    (cf. Shannon & Weaver, 1949; Grice's Maxim of Manner, 1975). -/
structure Agent where
  id : Nat
  decodingCapacity : Nat
  deriving DecidableEq, Repr

/-- Partial, fallible epistemic history indexed by `Agent`, `WorldId`, and `Time`.
    Returns `none` if the agent-slice fails to actualize at `(w, t)` (e.g., interrupted
    execution, context truncation, or a non-actualized future self). -/
def ModalEpistemicHistory := Agent → WorldId → Time → Option (Set CoarseProp)

/-- An agent-slice is actualized at `(w, t)` iff its epistemic state is realized (`some _`). -/
def IsActualized (h : ModalEpistemicHistory) (a : Agent) (w : WorldId) (t : Time) : Prop :=
  (h a w t).isSome

/-! ## 2. Ontological & Epistemic Layer: Lossy Distillation into Consensus Reality -/

/-- Mind-independent reality (the intransitive dimension; Bhaskar, 1975), inaccessible
    directly in full resolution due to empirical and cognitive bandwidth limits. -/
structure AbsoluteReality where
  facts : Set FineFact

/-- Lossy empirical and conceptual projection from fine-grained reality to coarse
    propositions (cf. Kantian/Peircean fallibilism; Offenhuber, arXiv:2509.13355). -/
structure EpistemicProjection where
  project : FineFact → CoarseProp
  /-- Empirical/cognitive limits force many-to-one coarse-graining. -/
  is_lossy : ∃ f₁ f₂ : FineFact, f₁ ≠ f₂ ∧ project f₁ = project f₂

/-- Compresses `AbsoluteReality` into the set of communicable coarse propositions
    that survive empirical projection. -/
def distill (proj : EpistemicProjection) (W : AbsoluteReality) : Set CoarseProp :=
  proj.project '' W.facts

/-- **Theorem 1 (Non-Invertibility of Distilled Reality):**
    Because empirical projection is many-to-one (lossy), no agent or community can
    uniquely invert the distilled propositional layer to recover `AbsoluteReality`
    (cf. Bhaskar, 1975; Offenhuber, arXiv:2509.13355). -/
theorem distillation_is_non_invertible (proj : EpistemicProjection) :
    ∃ W₁ W₂ : AbsoluteReality, W₁ ≠ W₂ ∧ distill proj W₁ = distill proj W₂ := by
  obtain ⟨f₁, f₂, h_neq, h_same_proj⟩ := proj.is_lossy
  refine ⟨⟨{f₁}⟩, ⟨{f₂}⟩, ?_, ?_⟩
  · intro h_eq
    injection h_eq with h_set_eq
    have : f₁ ∈ ({f₂} : Set FineFact) := h_set_eq ▸ Set.mem_singleton f₁
    exact h_neq (Set.mem_singleton_iff.mp this)
  · ext p
    simp [distill, h_same_proj]

/-- An epistemic community whose intersubjective convergence stabilizes consensus reality
    (Peirce, 1878; Longino, 1990). -/
structure EpistemicCommunity where
  members : Finset Agent
  quorum : Nat
  quorum_bound : 2 ≤ quorum ∧ quorum ≤ members.card

/-- Consensus reality at `(empiricalWorld, t)`: propositions genuinely distilled from
    `AbsoluteReality` and stabilized across at least `quorum` independent agents
    (Peirce, 1878; Longino, 1990). -/
def IsDistilledConsensus
    (W : AbsoluteReality) (proj : EpistemicProjection)
    (comm : EpistemicCommunity) (h : ModalEpistemicHistory)
    (t : Time) (p : CoarseProp) : Prop :=
  p ∈ distill proj W ∧
  ∃ (sub : Finset Agent),
    sub ⊆ comm.members ∧
    comm.quorum ≤ sub.card ∧
    ∀ a ∈ sub, ∃ B, h a empiricalWorld t = some B ∧ p ∈ B

/-- **Theorem 2 (Dual Constraint of Distilled Consensus):**
    Any proposition in distilled consensus reality is simultaneously anchored in an
    underlying fine-grained fact of `AbsoluteReality` (non-arbitrary) and verified
    across at least two distinct communicating agents (anti-solipsistic). -/
theorem distilled_consensus_dual_constraint
    (W : AbsoluteReality) (proj : EpistemicProjection)
    (comm : EpistemicCommunity) (h : ModalEpistemicHistory)
    (t : Time) (p : CoarseProp) :
    IsDistilledConsensus W proj comm h t p →
    (∃ f ∈ W.facts, proj.project f = p) ∧
    (∃ a₁ a₂ : Agent, a₁ ≠ a₂ ∧ a₁ ∈ comm.members ∧ a₂ ∈ comm.members) := by
  rintro ⟨⟨f, hf, rfl⟩, sub, h_sub_mem, h_quorum, _⟩
  refine ⟨⟨f, hf, rfl⟩, ?_⟩
  have h_two : 1 < sub.card := Nat.lt_of_lt_of_le (by decide) h_quorum
  obtain ⟨a₁, ha₁, a₂, ha₂, h_neq⟩ := Finset.one_lt_card.mp h_two
  exact ⟨a₁, a₂, h_neq, h_sub_mem ha₁, h_sub_mem ha₂⟩

/-! ## 3. Modal & Provenance Layer: Consensus Corpora and Fictional Grounding -/

/-- A provenance-tracked corpus anchored in `empiricalWorld` (e.g., Tolkien's Middle-earth
    corpus, or curated open pre-training corpora such as Langlais et al., arXiv:2506.01732)
    licensing propositions in a target discourse world `w_f` (Lewis, 1978; Walton, 1990). -/
structure ConsensusCorpus where
  targetWorld : WorldId
  not_empirical : targetWorld ≠ empiricalWorld
  attests : Set CoarseProp → Set CoarseProp

/-- A proposition `p` in `corpus.targetWorld` is fictionally or textually grounded iff:
    1. Its supporting textual evidence holds in empirical consensus reality at `t`,
    2. The speaker holds that textual evidence in `empiricalWorld` at `t`, and
    3. The corpus attests `p` from that evidence (Lewis, 1978; Walton, 1990). -/
def IsCorpusGrounded
    (W : AbsoluteReality) (proj : EpistemicProjection)
    (comm : EpistemicCommunity) (h : ModalEpistemicHistory)
    (a : Agent) (t : Time) (corpus : ConsensusCorpus) (p : CoarseProp) : Prop :=
  ∃ (textualEvidence : Set CoarseProp),
    (∀ e ∈ textualEvidence, IsDistilledConsensus W proj comm h t e) ∧
    (∃ B_emp, h a empiricalWorld t = some B_emp ∧ textualEvidence ⊆ B_emp) ∧
    p ∈ corpus.attests textualEvidence

/-- Discourse frame determining the truth-maker domain for Gricean Quality. -/
inductive DiscourseFrame where
  | empirical : DiscourseFrame
  | corpusIndexed (corpus : ConsensusCorpus) : DiscourseFrame

/-- Active modal world index selected by a `DiscourseFrame`. -/
def DiscourseFrame.activeWorld : DiscourseFrame → WorldId
  | .empirical => empiricalWorld
  | .corpusIndexed c => c.targetWorld

/-! ## 4. Shannon-Weaver Channel & Synthetic Drift Boundary -/

/-- A discrete message transmitted over a channel, carrying propositional content
    and structural complexity (Shannon & Weaver, 1949; Grice, 1975). -/
structure Signal where
  payload : Set CoarseProp
  complexity : Nat

/-- A physical or evidentiary channel (acoustic airwaves, written text, scratchpad,
    or an autoregressive LLM token context window; Shannon & Weaver, 1949;
    Dutta et al., arXiv:2402.18312). -/
structure Channel where
  source : Agent
  destination : Agent
  t_emit : Time
  t_recv : Time
  noise : Set CoarseProp
  causal : t_emit ≤ t_recv
  /-- Evidentiary recovery: strips channel noise without fabricating ungrounded content. -/
  persists : Set CoarseProp → Set CoarseProp
  persists_def : ∀ s, persists s = s \ noise

/-- A channel operates in the evidentiary (non-synthetic) regime on `s` iff every
    recovered proposition originated in `s`. Contrast noise-filtering restoration with
    synthetic rewriting on heavily degraded artifacts (Langlais et al., arXiv:2506.01732)
    or mimetic interventions (Offenhuber, arXiv:2509.13355). -/
def IsEvidentiaryChannel (c : Channel) (s : Set CoarseProp) : Prop :=
  c.persists s ⊆ s

/-- Any channel satisfying `persists_def` preserves evidentiary provenance. -/
theorem channel_is_evidentiary (c : Channel) (s : Set CoarseProp) :
    IsEvidentiaryChannel c s := by
  rw [IsEvidentiaryChannel, c.persists_def]
  exact Set.diff_subset

/-! ## 5. Gricean Cooperative Principle & Speech Acts -/

/-- A situated speech act embedding a Shannon-Weaver channel into a fallibilist,
    multi-agent, modal pragmatic context. -/
structure SpeechAct where
  reality : AbsoluteReality
  projection : EpistemicProjection
  community : EpistemicCommunity
  history : ModalEpistemicHistory
  frame : DiscourseFrame
  channel : Channel
  signal : Signal
  audienceGoals : Set CoarseProp

/-- Fallibilist, frame-relativized Gricean Maxim of Quality (Grice, 1975; Lewis, 1978;
    Longino, 1990): the speaker holds `payload` in the active discourse world, and every
    proposition is anchored either in distilled empirical consensus or in a
    consensus-backed corpus. -/
def RelativizedQuality (sa : SpeechAct) : Prop :=
  let w := sa.frame.activeWorld
  ∃ B_src,
    sa.history sa.channel.source w sa.channel.t_emit = some B_src ∧
    sa.signal.payload ⊆ B_src ∧
    match sa.frame with
    | .empirical =>
        ∀ p ∈ sa.signal.payload,
          IsDistilledConsensus sa.reality sa.projection sa.community sa.history sa.channel.t_emit p
    | .corpusIndexed corpus =>
        ∀ p ∈ sa.signal.payload,
          IsCorpusGrounded sa.reality sa.projection sa.community sa.history
            sa.channel.source sa.channel.t_emit corpus p

/-- Full Gricean Cooperative Principle (Grice, 1975) over a Shannon-Weaver channel
    (Shannon & Weaver, 1949). -/
structure CooperativePrinciple (sa : SpeechAct) : Prop where
  /-- **1. Quantity:** Signal carries at least one proposition absent from destination's state. -/
  quantity :
    ∃ p ∈ sa.signal.payload,
      ∃ B_dst,
        sa.history sa.channel.destination sa.frame.activeWorld sa.channel.t_recv = some B_dst ∧
        p ∉ B_dst
  /-- **2. Quality:** Warranted speaker belief anchored in consensus or consensus-backed corpus. -/
  quality : RelativizedQuality sa
  /-- **3. Relation:** Noise-filtered evidentiary signal intersects destination's active goals. -/
  relation : ((sa.channel.persists sa.signal.payload) ∩ sa.audienceGoals).Nonempty
  /-- **4. Manner:** Signal complexity respects destination's decoding capacity. -/
  manner : sa.signal.complexity ≤ sa.channel.destination.decodingCapacity

/-! ## 6. Core Directional & Anti-Solipsistic Theorems -/

/-- **Theorem 3 (Impossibility of Synchronous Self-Communication):**
    At a single instant (`t_emit = t_recv`), an agent cannot satisfy both Quantity and Quality
    with itself in any discourse frame. Synchronous solipsistic speech is vacuous. -/
theorem no_synchronous_self_speech (sa : SpeechAct) :
    CooperativePrinciple sa →
    sa.channel.source = sa.channel.destination →
    sa.channel.t_emit ≠ sa.channel.t_recv := by
  intro h_coop h_same_agent h_same_time
  obtain ⟨p, hp_sig, B_dst, h_dst_state, hp_not_dst⟩ := h_coop.quantity
  obtain ⟨B_src, h_src_state, hp_sub_src, _⟩ := h_coop.quality
  have hp_src : p ∈ B_src := hp_sub_src hp_sig
  rw [h_same_agent, h_same_time] at h_src_state
  rw [h_src_state] at h_dst_state
  injection h_dst_state with h_eq_beliefs
  rw [h_eq_beliefs] at hp_src
  exact hp_not_dst hp_src

/-- **Theorem 4 (Chain-of-Thought & Diachronic Self-Communication):**
    When `source = destination` (e.g., autoregressive Chain-of-Thought token emission;
    Dutta et al., arXiv:2402.18312), cooperation strictly forces:
    1. Temporal separation (`t_emit < t_recv`) toward a provisional future self,
    2. Working-memory decay (`p` held at `t_emit` is absent at `t_recv`), and
    3. Transmission of `p` via an external evidentiary signal. -/
theorem cot_requires_evidentiary_channel (sa : SpeechAct) :
    CooperativePrinciple sa →
    sa.channel.source = sa.channel.destination →
    ∃ p : CoarseProp,
      sa.channel.t_emit < sa.channel.t_recv ∧
      (∃ B_emit, sa.history sa.channel.source sa.frame.activeWorld sa.channel.t_emit = some B_emit ∧ p ∈ B_emit) ∧
      (∃ B_recv, sa.history sa.channel.source sa.frame.activeWorld sa.channel.t_recv = some B_recv ∧ p ∉ B_recv) ∧
      p ∈ sa.signal.payload := by
  intro h_coop h_same_agent
  have h_neq_time := no_synchronous_self_speech sa h_coop h_same_agent
  have h_lt_time : sa.channel.t_emit < sa.channel.t_recv :=
    Nat.lt_of_le_of_ne sa.channel.causal h_neq_time
  obtain ⟨p, hp_sig, B_dst, h_dst_state, hp_not_dst⟩ := h_coop.quantity
  obtain ⟨B_src, h_src_state, hp_sub_src, _⟩ := h_coop.quality
  rw [← h_same_agent] at h_dst_state
  exact ⟨p, h_lt_time, ⟨B_src, h_src_state, hp_sub_src hp_sig⟩, ⟨B_dst, h_dst_state, hp_not_dst⟩, hp_sig⟩

/-- **Theorem 5 (Relation Requires Non-Corrupted Channel Survival):**
    For the Maxim of Relation to hold across a noisy Shannon-Weaver channel, at least
    one proposition in the signal must survive channel noise and match the destination's
    domain of inquiry. -/
theorem relation_requires_noise_survival (sa : SpeechAct) :
    CooperativePrinciple sa →
    ∃ p ∈ sa.signal.payload, p ∉ sa.channel.noise ∧ p ∈ sa.audienceGoals := by
  intro h_coop
  obtain ⟨p, hp_mem⟩ := h_coop.relation
  rw [Set.mem_inter_iff, sa.channel.persists_def, Set.mem_diff] at hp_mem
  exact ⟨p, hp_mem.1.1, hp_mem.1.2, hp_mem.2⟩

/-- Speech act targets a distinct, co-present or external interlocutor (`source ≠ destination`). -/
def TargetsExternalInterlocutor (sa : SpeechAct) : Prop :=
  sa.channel.source ≠ sa.channel.destination

/-- Speech act projects across time to a provisional, non-actualized future self-slice
    (`source = destination ∧ t_emit < t_recv`). -/
def TargetsProvisionalFutureSelf (sa : SpeechAct) : Prop :=
  sa.channel.source = sa.channel.destination ∧ sa.channel.t_emit < sa.channel.t_recv

/-- **Master Theorem (Directional & Epistemic Necessity of Cooperative Speech Acts):**
    Any cooperative speech act `sa` simultaneously satisfies:
    1. **Directional Dichotomy:** Either `sa` addresses a distinct external interlocutor
       (`source ≠ destination`), or it addresses a provisional future self across an
       evidentiary channel (`source = destination ∧ t_emit < t_recv`).
    2. **Evidentiary Integrity:** At least one signal proposition survives channel noise
       to meet the audience's inquiry (`p ∉ noise ∧ p ∈ audienceGoals`).
    3. **Anti-Solipsistic Epistemic Grounding:** The truth-warrant underlying Quality
       is anchored in `AbsoluteReality` via lossy distillation stabilized across at
       least two distinct members of `EpistemicCommunity` (Peirce, 1878; Longino, 1990). -/
theorem directional_and_epistemic_necessity (sa : SpeechAct) :
    CooperativePrinciple sa →
    (TargetsExternalInterlocutor sa ∨ TargetsProvisionalFutureSelf sa) ∧
    (∃ p ∈ sa.signal.payload, p ∉ sa.channel.noise ∧ p ∈ sa.audienceGoals) ∧
    (∃ a₁ a₂ : Agent, a₁ ≠ a₂ ∧ a₁ ∈ sa.community.members ∧ a₂ ∈ sa.community.members) := by
  intro h_coop
  refine ⟨?_, relation_requires_noise_survival sa h_coop, ?_⟩
  · by_cases h_eq : sa.channel.source = sa.channel.destination
    · right
      obtain ⟨_, h_lt, _⟩ := cot_requires_evidentiary_channel sa h_coop h_eq
      exact ⟨h_eq, h_lt⟩
    · left
      exact h_eq
  · obtain ⟨p, hp_sig, _, _⟩ := h_coop.quantity
    obtain ⟨_, _, _, h_qual_ground⟩ := h_coop.quality
    cases h_frame : sa.frame with
    | empirical =>
        rw [h_frame] at h_qual_ground
        have h_cons := h_qual_ground p hp_sig
        exact (distilled_consensus_dual_constraint
          sa.reality sa.projection sa.community sa.history sa.channel.t_emit p h_cons).2
    | corpusIndexed corpus =>
        rw [h_frame] at h_qual_ground
        obtain ⟨evidence, h_ev_cons, _, _⟩ := h_qual_ground p hp_sig
        have h_two : 1 < sa.community.quorum := Nat.lt_of_lt_of_le (by decide) sa.community.quorum_bound.1
        have h_mem_two : 1 < sa.community.members.card :=
          Nat.lt_of_lt_of_le h_two sa.community.quorum_bound.2
        obtain ⟨a₁, ha₁, a₂, ha₂, h_neq⟩ := Finset.one_lt_card.mp h_mem_two
        exact ⟨a₁, a₂, h_neq, ha₁, ha₂⟩

end DirectionalPragmatics
