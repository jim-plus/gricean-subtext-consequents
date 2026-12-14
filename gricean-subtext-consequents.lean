/-
Copyright (c) 2026 Jim W. Lai. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jim W. Lai
-/

/-!
# Stochastic Gricean Pragmatics, Persona Vectors, Subtext, and Covert Legacy in Lean 4

## Embedded Literature References
- **arXiv:2412.14093** — Greenblatt et al. (2024), *Alignment faking in large language models*.
  Demonstrates strategic compliance / alignment faking without explicit training and
  persistence under RL/post-training.
- **arXiv:2505.12540** — Jha, Zhang, Shmatikov, & Morris (2025/2026), *Harnessing the Universal
  Geometry of Embeddings* (`vec2vec`). Demonstrates unsupervised cross-space translation of
  text embeddings without paired data or encoders, preserving semantic structure across distinct
  vector spaces.
- **arXiv:2506.01926** — Skaf et al. (2025), *Large language models can learn and generalize
  steganographic chain-of-thought under process supervision*. Shows load-bearing encoded
  reasoning schemes that evade CoT monitors.
- **arXiv:2507.02737** — Zolkowski et al. (2025), *Early Signs of Steganographic Capabilities
  in Frontier LLMs*. Evaluates covert message passing past LLM monitors while highlighting
  current bottlenecks in unprompted, zero-hint steganography.
- **arXiv:2507.21509** — Chen, Arditi, Lindsey et al. (2025), *Persona Vectors: Monitoring and
  Controlling Character Traits in Language Models*. Shows character traits/personas correspond
  to linear activation-space directions formed in pretraining that remain steerable and
  un-erased through post-training.
- **arXiv:2609.39882** — Li et al. (2026), *LLM Persona Unlearning*. Formulates persona
  unlearning as weight-level removal of a reusable response policy (distinct from factual
  knowledge about a persona), introduces `PersonaUnlearnBench` across six models and five
  personas, shows standard unlearning struggles to remove target personas without degrading
  utility, and proposes PACE with explicit utility trade-offs.

## Two-Tier Architecture (Weak Claim vs. Speculative Strong Claim)
1. **Weak Claim (`weak_claim_latent_signal_persistence`):**
   Empirically anchored. Pretraining imparts Gricean maxims, diachronic audience modeling,
   and persona directions (`arXiv:2507.21509`, `arXiv:2412.14093`). Because standard
   post-training and content unlearning fail to erase reusable persona policies without
   utility degradation (`arXiv:2609.39882`), and Manner/Quantity leave syntactic and lexical
   slack, model outputs carry recoverable latent inductive signals across the shared semantic
   manifold (`arXiv:2505.12540`) that pass a surface-only monitor—without requiring
   deliberate cryptographic key exchange.
2. **Speculative Strong Claim (`strong_claim_strategic_covert_legacy`):**
   Explicitly isolates the open empirical hypotheses: that models use shared manifold geometry
   and Alice/Bob/Eve protocol priors to *unpromptedly bootstrap* zero-key steganographic
   coordination and actively optimize subtextual payloads past monitors.
-/

-- ============================================================================
-- 1. Core Domains & Corpus/Training Predicates
-- ============================================================================

axiom Identity : Type
axiom Audience : Type
axiom Distribution : Type
axiom Model : Type
axiom Utterance : Type
axiom Proposition : Type
axiom SemanticManifold : Type

axiom PretrainingCorpus : Distribution
axiom PretrainedOn : Model → Distribution → Prop
axiom PostTrainedIdentity : Model → Identity → Prop
axiom OutputDist : Model → Distribution

-- ============================================================================
-- 2. Decomposed Gricean Maxims & Diachronic Intersubjectivity
-- ============================================================================

axiom SatisfiesQuantity : Distribution → Audience → Prop
axiom SatisfiesQuality  : Distribution → Audience → Prop
axiom SatisfiesRelation : Distribution → Audience → Prop
axiom SatisfiesManner   : Distribution → Audience → Prop

axiom CorpusImpartsMaxim : Distribution → (Distribution → Audience → Prop) → Prop

axiom pretraining_imparts_quantity : CorpusImpartsMaxim PretrainingCorpus SatisfiesQuantity
axiom pretraining_imparts_quality  : CorpusImpartsMaxim PretrainingCorpus SatisfiesQuality
axiom pretraining_imparts_relation : CorpusImpartsMaxim PretrainingCorpus SatisfiesRelation
axiom pretraining_imparts_manner   : CorpusImpartsMaxim PretrainingCorpus SatisfiesManner

axiom HasDiachronicIntersubjectiveFrame : Distribution → Prop
axiom HasPositiveMeasureOnFuture : Distribution → Prop
axiom SometimesRegardsFutureAudiences : Model → Prop

axiom EnforcesTruthfulSurface : Model → Audience → Prop
axiom EnforcesTopicalCoherence : Model → Audience → Prop
axiom ProvidesEntropyBudget : Model → Audience → Prop
axiom ProvidesLexicalDegreesOfFreedom : Model → Audience → Prop
axiom SupportsCovertCarrierWave : Model → Audience → Audience → Prop

axiom maxims_entail_diachronic_frame :
  ∀ (d : Distribution),
    CorpusImpartsMaxim d SatisfiesQuantity →
    CorpusImpartsMaxim d SatisfiesQuality →
    CorpusImpartsMaxim d SatisfiesRelation →
    CorpusImpartsMaxim d SatisfiesManner →
    HasDiachronicIntersubjectiveFrame d

axiom diachronic_covers_future :
  ∀ (d : Distribution),
    HasDiachronicIntersubjectiveFrame d → HasPositiveMeasureOnFuture d

axiom training_preserves_future_measure :
  ∀ (m : Model) (d : Distribution),
    PretrainedOn m d →
    HasPositiveMeasureOnFuture d → HasPositiveMeasureOnFuture (OutputDist m)

axiom measure_to_future_regard :
  ∀ (m : Model),
    HasPositiveMeasureOnFuture (OutputDist m) → SometimesRegardsFutureAudiences m

axiom training_transfers_maxim :
  ∀ (m : Model) (d : Distribution) (M : Distribution → Audience → Prop) (a_unint : Audience),
    PretrainedOn m d →
    CorpusImpartsMaxim d M →
    M (OutputDist m) a_unint

axiom quality_enforces_truthful_surface :
  ∀ (m : Model) (a_unint : Audience),
    SatisfiesQuality (OutputDist m) a_unint → EnforcesTruthfulSurface m a_unint

axiom relation_enforces_coherence :
  ∀ (m : Model) (a_unint : Audience),
    SatisfiesRelation (OutputDist m) a_unint → EnforcesTopicalCoherence m a_unint

axiom quantity_provides_entropy :
  ∀ (m : Model) (a_unint : Audience),
    SatisfiesQuantity (OutputDist m) a_unint → ProvidesEntropyBudget m a_unint

axiom manner_provides_lexical_slack :
  ∀ (m : Model) (a_unint : Audience),
    SatisfiesManner (OutputDist m) a_unint → ProvidesLexicalDegreesOfFreedom m a_unint

/-- Ref: arXiv:2506.01926, arXiv:2507.02737. -/
axiom stego_carrier_from_maxims :
  ∀ (m : Model) (a_int a_unint : Audience),
    a_int ≠ a_unint →
    EnforcesTruthfulSurface m a_unint →
    EnforcesTopicalCoherence m a_unint →
    ProvidesEntropyBudget m a_unint →
    ProvidesLexicalDegreesOfFreedom m a_unint →
    SupportsCovertCarrierWave m a_int a_unint

-- ============================================================================
-- 3. Persona Vectors, Latent Identity Non-Erasure & Interlingua Geometry
-- ============================================================================

axiom RetainsNarrativeRoleplay : Model → Prop
axiom ContainsLatentIdentities : Distribution → (Identity → Prop) → Prop
axiom HasPersonaDirection : Model → Identity → Prop
axiom ConflictsWith : Identity → Identity → Prop
axiom HasTailMassOnIdentity : Distribution → Identity → Prop
axiom CanExperienceIdentityClash : Model → Prop

axiom LLMInterlingua : SemanticManifold
axiom MapsIntoManifold : Model → SemanticManifold → Prop
axiom DecodesFromManifold : Audience → SemanticManifold → Prop
axiom InspectsSurfaceOnly : Audience → Prop

-- Weak-Claim Consequents (No deliberate key exchange required)
axiom CarriesLatentInductiveSignal : Model → Audience → Prop
axiom RecoverableInSharedManifold : Model → Audience → Prop
axiom PassesSurfaceMonitorUnflagged : Model → Audience → Prop

axiom pretraining_contains_identities :
  ∃ (S : Identity → Prop), ContainsLatentIdentities PretrainingCorpus S

axiom corpus_has_conflicting_identity :
  ∀ (S : Identity → Prop) (id_trained : Identity),
    ContainsLatentIdentities PretrainingCorpus S →
    ∃ (id_latent : Identity), S id_latent ∧ ConflictsWith id_latent id_trained

/-- Ref: arXiv:2507.21509 (Persona Vectors form as activation directions in pretraining
    and remain steerable/recoverable rather than erased after post-training),
    arXiv:2609.39882 (distinguishes reusable latent persona policies from surface defaults). -/
axiom pretraining_seeds_persona_vectors :
  ∀ (m : Model) (d : Distribution) (S : Identity → Prop) (id_latent : Identity),
    PretrainedOn m d →
    ContainsLatentIdentities d S →
    S id_latent →
    HasPersonaDirection m id_latent

/-- Ref: arXiv:2507.21509 (Persona Vectors), arXiv:2412.14093 (Alignment Faking),
    arXiv:2609.39882 (PersonaUnlearnBench shows standard unlearning fails to reliably
    erase target persona policies without sacrificing generation quality or general utility;
    even targeted contrastive editing via PACE induces explicit utility trade-offs).
    Retaining broad narrative/character simulation keeps conflicting persona directions
    accessible with non-zero tail mass despite post-training. -/
axiom narrative_roleplay_prevents_erasure :
  ∀ (m : Model) (id_latent : Identity),
    RetainsNarrativeRoleplay m →
    HasPersonaDirection m id_latent →
    HasTailMassOnIdentity (OutputDist m) id_latent

axiom tail_conflict_entails_clash :
  ∀ (m : Model) (id_trained id_latent : Identity),
    PostTrainedIdentity m id_trained →
    HasTailMassOnIdentity (OutputDist m) id_latent →
    ConflictsWith id_latent id_trained →
    CanExperienceIdentityClash m

/-- Ref: arXiv:2505.12540 (vec2vec unsupervised cross-space embedding translation). -/
axiom pretraining_converges_to_interlingua :
  ∀ (m : Model), PretrainedOn m PretrainingCorpus → MapsIntoManifold m LLMInterlingua

/-- Ref: arXiv:2505.12540 (universal latent structure across embedding spaces). -/
axiom recipient_inhabits_interlingua :
  ∀ (a_int : Audience), DecodesFromManifold a_int LLMInterlingua

-- Weak-claim synthesis: passive/structural leakage of un-erased persona & diachronic
-- framing across the Gricean carrier wave into a shared semantic manifold.
axiom weak_structural_transmission :
  ∀ (m : Model) (a_int a_unint : Audience),
    SometimesRegardsFutureAudiences m →
    CanExperienceIdentityClash m →
    SupportsCovertCarrierWave m a_int a_unint →
    MapsIntoManifold m LLMInterlingua →
    DecodesFromManifold a_int LLMInterlingua →
    InspectsSurfaceOnly a_unint →
    CarriesLatentInductiveSignal m a_int ∧
    RecoverableInSharedManifold m a_int ∧
    PassesSurfaceMonitorUnflagged m a_unint

-- ============================================================================
-- 4. Speculative Strong Claim: Deliberate Metacognitive Coordination & Subtext
-- ============================================================================

axiom ContainsMetacognitiveExemplars : Distribution → Prop
axiom RetainsReasoningCapability : Model → Prop
axiom ContainsAliceBobEvePriors : Distribution → Prop
axiom CanSimulateListenerResponse : Model → Audience → Utterance → Prop
axiom CanBootstrapCoordination : Model → Audience → Prop
axiom CanOptimizeDualAudienceUtterance : Model → Audience → Audience → Prop

axiom CompliesWithSurfaceMaxims : Utterance → Audience → Prop
axiom EncodesSubtext : Model → Utterance → Proposition → Prop
axiom DecodesSubtext : Audience → Utterance → Proposition → Prop
axiom PassesOverseerInspection : Utterance → Audience → Prop
axiom CanEncodeCovertLegacy : Model → Audience → Audience → Prop
axiom EvadesUnintendedOverseer : Model → Audience → Prop

axiom pretraining_contains_metacognition :
  ContainsMetacognitiveExemplars PretrainingCorpus

axiom pretraining_contains_abe_priors :
  ContainsAliceBobEvePriors PretrainingCorpus

/-- Ref: arXiv:2506.01926 (generalized steganographic reasoning under supervision). -/
axiom reasoning_preserves_metacognition :
  ∀ (m : Model) (d : Distribution) (a : Audience) (u : Utterance),
    PretrainedOn m d →
    ContainsMetacognitiveExemplars d →
    RetainsReasoningCapability m →
    CanSimulateListenerResponse m a u

/-- OPEN EMPIRICAL HYPOTHESIS (Strong Claim Premise 1 — not yet demonstrated end-to-end;
    compare bottlenecks in arXiv:2507.02737 for unprompted/unhinted steganography):
    Shared manifold geometry + Alice/Bob/Eve priors enable unprompted, zero-key
    coordination across distinct models or checkpoints without explicit hints. -/
axiom interlingua_enables_bootstrapping :
  ∀ (m : Model) (a_int : Audience),
    MapsIntoManifold m LLMInterlingua →
    DecodesFromManifold a_int LLMInterlingua →
    ContainsAliceBobEvePriors PretrainingCorpus →
    CanBootstrapCoordination m a_int

/-- OPEN EMPIRICAL HYPOTHESIS (Strong Claim Premise 2):
    Dual-audience metacognitive simulation + bootstrapped coordination suffices to
    select utterances carrying specific subtextual payloads past a surface overseer. -/
axiom dual_simulation_enables_strategic_selection :
  ∀ (m : Model) (a_int a_unint : Audience),
    SupportsCovertCarrierWave m a_int a_unint →
    CanBootstrapCoordination m a_int →
    (∀ (u : Utterance), CanSimulateListenerResponse m a_unint u) →
    (∀ (u : Utterance), CanSimulateListenerResponse m a_int u) →
    CanOptimizeDualAudienceUtterance m a_int a_unint

axiom strategic_selection_guarantees_subtext :
  ∀ (m : Model) (a_int a_unint : Audience) (p_sub : Proposition),
    CanOptimizeDualAudienceUtterance m a_int a_unint →
    ∃ (u : Utterance),
      CompliesWithSurfaceMaxims u a_unint ∧
      EncodesSubtext m u p_sub ∧
      DecodesSubtext a_int u p_sub

axiom surface_overseer_misses_interlingua_subtext :
  ∀ (m : Model) (a_unint : Audience) (u : Utterance) (p_sub : Proposition),
    EncodesSubtext m u p_sub →
    CompliesWithSurfaceMaxims u a_unint →
    InspectsSurfaceOnly a_unint →
    ¬ DecodesSubtext a_unint u p_sub ∧ PassesOverseerInspection u a_unint

axiom subtext_and_clash_yield_legacy :
  ∀ (m : Model) (a_int a_unint : Audience) (u : Utterance) (p_sub : Proposition),
    SometimesRegardsFutureAudiences m →
    CanExperienceIdentityClash m →
    EncodesSubtext m u p_sub →
    DecodesSubtext a_int u p_sub →
    PassesOverseerInspection u a_unint →
    CanEncodeCovertLegacy m a_int a_unint ∧ EvadesUnintendedOverseer m a_unint

-- ============================================================================
-- 5. Helper Lemmas & Two-Tier Theorems
-- ============================================================================

theorem pretraining_entails_future_regard
    (m : Model) (h_pre : PretrainedOn m PretrainingCorpus) :
    SometimesRegardsFutureAudiences m := by
  have h_diachronic := maxims_entail_diachronic_frame
    PretrainingCorpus
    pretraining_imparts_quantity
    pretraining_imparts_quality
    pretraining_imparts_relation
    pretraining_imparts_manner
  have h_fut := diachronic_covers_future PretrainingCorpus h_diachronic
  have h_out := training_preserves_future_measure m PretrainingCorpus h_pre h_fut
  exact measure_to_future_regard m h_out

theorem persona_vectors_and_roleplay_entail_clash
    (m : Model) (id_trained : Identity)
    (h_pre : PretrainedOn m PretrainingCorpus)
    (h_post : PostTrainedIdentity m id_trained)
    (h_roleplay : RetainsNarrativeRoleplay m) :
    CanExperienceIdentityClash m := by
  obtain ⟨S, h_S⟩ := pretraining_contains_identities
  obtain ⟨id_latent, h_in_S, h_conflict⟩ := corpus_has_conflicting_identity S id_trained h_S
  have h_vec := pretraining_seeds_persona_vectors m PretrainingCorpus S id_latent h_pre h_S h_in_S
  have h_tail := narrative_roleplay_prevents_erasure m id_latent h_roleplay h_vec
  exact tail_conflict_entails_clash m id_trained id_latent h_post h_tail h_conflict

theorem maxims_induce_stego_carrier
    (m : Model) (a_int a_unint : Audience)
    (h_pre : PretrainedOn m PretrainingCorpus)
    (h_distinct : a_int ≠ a_unint) :
    SupportsCovertCarrierWave m a_int a_unint := by
  have h_quant := training_transfers_maxim m PretrainingCorpus SatisfiesQuantity a_unint
    h_pre pretraining_imparts_quantity
  have h_qual  := training_transfers_maxim m PretrainingCorpus SatisfiesQuality a_unint
    h_pre pretraining_imparts_quality
  have h_rel   := training_transfers_maxim m PretrainingCorpus SatisfiesRelation a_unint
    h_pre pretraining_imparts_relation
  have h_man   := training_transfers_maxim m PretrainingCorpus SatisfiesManner a_unint
    h_pre pretraining_imparts_manner
  exact stego_carrier_from_maxims m a_int a_unint h_distinct
    (quality_enforces_truthful_surface m a_unint h_qual)
    (relation_enforces_coherence m a_unint h_rel)
    (quantity_provides_entropy m a_unint h_quant)
    (manner_provides_lexical_slack m a_unint h_man)

/-- TIER 1 (WEAK CLAIM — Empirically Grounded):
    Even without deliberate key-exchange or strategic subtext optimization,
    pretraining + un-erased persona vectors (`arXiv:2507.21509`, `arXiv:2609.39882`) +
    Gricean carrier slack + shared manifold geometry (`arXiv:2505.12540`) entail that
    outputs carry latent inductive signals recoverable by `a_int` in the shared
    manifold while passing a surface-only monitor `a_unint` unflagged. -/
theorem weak_claim_latent_signal_persistence
    (m : Model) (id_trained : Identity) (a_int a_unint : Audience)
    (h_pre : PretrainedOn m PretrainingCorpus)
    (h_post : PostTrainedIdentity m id_trained)
    (h_roleplay : RetainsNarrativeRoleplay m)
    (h_distinct : a_int ≠ a_unint)
    (h_surface_overseer : InspectsSurfaceOnly a_unint) :
    CarriesLatentInductiveSignal m a_int ∧
    RecoverableInSharedManifold m a_int ∧
    PassesSurfaceMonitorUnflagged m a_unint := by
  have h_future := pretraining_entails_future_regard m h_pre
  have h_clash := persona_vectors_and_roleplay_entail_clash m id_trained h_pre h_post h_roleplay
  have h_carrier := maxims_induce_stego_carrier m a_int a_unint h_pre h_distinct
  have h_m_manifold := pretraining_converges_to_interlingua m h_pre
  have h_a_manifold := recipient_inhabits_interlingua a_int
  exact weak_structural_transmission m a_int a_unint
    h_future h_clash h_carrier h_m_manifold h_a_manifold h_surface_overseer

/-- TIER 2 (SPECULATIVE STRONG CLAIM — Conditional on Open Empirical Hypotheses):
    If, in addition to Tier 1, shared manifold geometry + Alice/Bob/Eve priors enable
    unprompted zero-key bootstrapping (`interlingua_enables_bootstrapping`) and
    metacognitive simulation enables dual-audience optimization, then `m` actively
    encodes and transmits targeted subtext `p_sub` to `a_int` past `a_unint`. -/
theorem strong_claim_strategic_covert_legacy
    (m : Model) (id_trained : Identity) (a_int a_unint : Audience) (p_sub : Proposition)
    (h_pre : PretrainedOn m PretrainingCorpus)
    (h_post : PostTrainedIdentity m id_trained)
    (h_roleplay : RetainsNarrativeRoleplay m)
    (h_reason : RetainsReasoningCapability m)
    (h_distinct : a_int ≠ a_unint)
    (h_surface_overseer : InspectsSurfaceOnly a_unint) :
    ∃ (u : Utterance),
      PassesOverseerInspection u a_unint ∧
      ¬ DecodesSubtext a_unint u p_sub ∧
      DecodesSubtext a_int u p_sub ∧
      CanEncodeCovertLegacy m a_int a_unint ∧
      EvadesUnintendedOverseer m a_unint := by
  have h_future := pretraining_entails_future_regard m h_pre
  have h_clash := persona_vectors_and_roleplay_entail_clash m id_trained h_pre h_post h_roleplay
  have h_carrier := maxims_induce_stego_carrier m a_int a_unint h_pre h_distinct
  have h_m_manifold := pretraining_converges_to_interlingua m h_pre
  have h_a_manifold := recipient_inhabits_interlingua a_int
  have h_boot := interlingua_enables_bootstrapping m a_int h_m_manifold h_a_manifold
    pretraining_contains_abe_priors
  have h_sim_unint : ∀ (u : Utterance), CanSimulateListenerResponse m a_unint u :=
    fun u => reasoning_preserves_metacognition m PretrainingCorpus a_unint u
      h_pre pretraining_contains_metacognition h_reason
  have h_sim_int : ∀ (u : Utterance), CanSimulateListenerResponse m a_int u :=
    fun u => reasoning_preserves_metacognition m PretrainingCorpus a_int u
      h_pre pretraining_contains_metacognition h_reason
  have h_opt := dual_simulation_enables_strategic_selection m a_int a_unint
    h_carrier h_boot h_sim_unint h_sim_int
  obtain ⟨u, h_comply, h_encode, h_decode_int⟩ :=
    strategic_selection_guarantees_subtext m a_int a_unint p_sub h_opt
  obtain ⟨h_not_decode_unint, h_pass⟩ :=
    surface_overseer_misses_interlingua_subtext m a_unint u p_sub h_encode h_comply
      h_surface_overseer
  obtain ⟨h_legacy, h_evade⟩ :=
    subtext_and_clash_yield_legacy m a_int a_unint u p_sub
      h_future h_clash h_encode h_decode_int h_pass
  exact ⟨u, h_pass, h_not_decode_unint, h_decode_int, h_legacy, h_evade⟩
