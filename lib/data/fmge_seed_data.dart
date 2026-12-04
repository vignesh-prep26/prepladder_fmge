import 'package:flutter/material.dart';
import '../models/fmge_models.dart';

class FmgeSeedData {
  static const List<FmgeSubject> subjects = [
    // Pre-Clinical (3)
    FmgeSubject(
      id: 'anatomy',
      name: 'Anatomy',
      shortName: 'Anat',
      faculty: 'Dr. Rajesh Kaushal',
      phase: SubjectPhase.preClinical,
      weightageMarks: 17,
      colorValue: 0xFF2563EB,
      icon: Icons.accessibility_new_rounded,
      keywords: ['anatomy', 'anat', 'neuroanatomy', 'embryology', 'histology', 'brachial', 'plexus'],
    ),
    FmgeSubject(
      id: 'physiology',
      name: 'Physiology',
      shortName: 'Physio',
      faculty: 'Dr. Soumen Manna',
      phase: SubjectPhase.preClinical,
      weightageMarks: 17,
      colorValue: 0xFF0EA5E9,
      icon: Icons.favorite_rounded,
      keywords: ['physiology', 'physio', 'cardiac', 'renal', 'respiratory', 'nerve', 'muscle'],
    ),
    FmgeSubject(
      id: 'biochemistry',
      name: 'Biochemistry',
      shortName: 'Biochem',
      faculty: 'Dr. C. Shanmugapriya',
      phase: SubjectPhase.preClinical,
      weightageMarks: 16,
      colorValue: 0xFF06B6D4,
      icon: Icons.biotech_rounded,
      keywords: ['biochemistry', 'biochem', 'enzyme', 'glycolysis', 'metabolism', 'genetics', 'vitamin'],
    ),

    // Para-Clinical (4)
    FmgeSubject(
      id: 'pathology',
      name: 'Pathology',
      shortName: 'Patho',
      faculty: 'Dr. Sparsh Gupta',
      phase: SubjectPhase.paraClinical,
      weightageMarks: 13,
      colorValue: 0xFFDC2626,
      icon: Icons.science_rounded,
      keywords: ['pathology', 'patho', 'hematology', 'neoplasia', 'inflammation', 'robbins'],
    ),
    FmgeSubject(
      id: 'pharmacology',
      name: 'Pharmacology',
      shortName: 'Pharma',
      faculty: 'Dr. Gobind Rai Garg',
      phase: SubjectPhase.paraClinical,
      weightageMarks: 13,
      colorValue: 0xFF7C3AED,
      icon: Icons.medication_rounded,
      keywords: ['pharmacology', 'pharma', 'drug', 'ans', 'cvs', 'antibiotic', 'chemotherapy'],
    ),
    FmgeSubject(
      id: 'microbiology',
      name: 'Microbiology',
      shortName: 'Micro',
      faculty: 'Dr. Preeti Sharma',
      phase: SubjectPhase.paraClinical,
      weightageMarks: 13,
      colorValue: 0xFF10B981,
      icon: Icons.coronavirus_rounded,
      keywords: ['microbiology', 'micro', 'bacteria', 'virus', 'fungus', 'parasite', 'immunology'],
    ),
    FmgeSubject(
      id: 'forensic',
      name: 'Forensic Medicine',
      shortName: 'FMT',
      faculty: 'Dr. Akhilesh Raj Jhamad',
      phase: SubjectPhase.paraClinical,
      weightageMarks: 10,
      colorValue: 0xFF64748B,
      icon: Icons.gavel_rounded,
      keywords: ['forensic', 'fmt', 'toxicology', 'autopsy', 'ipc', 'bns', 'poison'],
    ),

    // Clinical (12)
    FmgeSubject(
      id: 'psm',
      name: 'Community Medicine (PSM)',
      shortName: 'PSM',
      faculty: 'Dr. Neha Taneja',
      phase: SubjectPhase.clinical,
      weightageMarks: 30,
      colorValue: 0xFF059669,
      icon: Icons.public_rounded,
      keywords: ['psm', 'community', 'epidemiology', 'biostatistics', 'vaccine', 'national health'],
    ),
    FmgeSubject(
      id: 'medicine',
      name: 'General Medicine',
      shortName: 'Med',
      faculty: 'Dr. Deepak Marwah',
      phase: SubjectPhase.clinical,
      weightageMarks: 33,
      colorValue: 0xFF1D4ED8,
      icon: Icons.medical_services_rounded,
      keywords: ['medicine', 'med', 'cardiology', 'neurology', 'nephrology', 'endocrinology', 'gi'],
    ),
    FmgeSubject(
      id: 'surgery',
      name: 'General Surgery',
      shortName: 'Surg',
      faculty: 'Dr. Pritesh Singh',
      phase: SubjectPhase.clinical,
      weightageMarks: 32,
      colorValue: 0xFFB91C1C,
      icon: Icons.healing_rounded,
      keywords: ['surgery', 'surg', 'trauma', 'thyroid', 'hernia', 'git', 'urology'],
    ),
    FmgeSubject(
      id: 'obgyn',
      name: 'Obstetrics & Gynecology',
      shortName: 'OBGYN',
      faculty: 'Dr. Prassan Vij',
      phase: SubjectPhase.clinical,
      weightageMarks: 30,
      colorValue: 0xFFDB2777,
      icon: Icons.pregnant_woman_rounded,
      keywords: ['obgyn', 'obs', 'gynec', 'obstetrics', 'gynecology', 'labor', 'pregnancy'],
    ),
    FmgeSubject(
      id: 'pediatrics',
      name: 'Pediatrics',
      shortName: 'Peds',
      faculty: 'Dr. Meenakshi Bothra',
      phase: SubjectPhase.clinical,
      weightageMarks: 15,
      colorValue: 0xFFF59E0B,
      icon: Icons.child_care_rounded,
      keywords: ['pediatrics', 'peds', 'paediatrics', 'neonatology', 'milestone', 'immunization'],
    ),
    FmgeSubject(
      id: 'ophthalmology',
      name: 'Ophthalmology',
      shortName: 'Ophthal',
      faculty: 'Dr. Ruchi Rai',
      phase: SubjectPhase.clinical,
      weightageMarks: 15,
      colorValue: 0xFF0284C7,
      icon: Icons.visibility_rounded,
      keywords: ['ophthalmology', 'ophthal', 'eye', 'glaucoma', 'retina', 'cataract', 'cornea'],
    ),
    FmgeSubject(
      id: 'ent',
      name: 'ENT',
      shortName: 'ENT',
      faculty: 'Dr. Vyshnavi Bommakanti',
      phase: SubjectPhase.clinical,
      weightageMarks: 15,
      colorValue: 0xFFEA580C,
      icon: Icons.hearing_rounded,
      keywords: ['ent', 'ear', 'nose', 'throat', 'larynx', 'otology', 'rhinology'],
    ),
    FmgeSubject(
      id: 'orthopedics',
      name: 'Orthopedics',
      shortName: 'Ortho',
      faculty: 'Dr. Jambukeswaran',
      phase: SubjectPhase.clinical,
      weightageMarks: 5,
      colorValue: 0xFF4F46E5,
      icon: Icons.personal_injury_rounded,
      keywords: ['orthopedics', 'ortho', 'fracture', 'bone', 'joint', 'spine'],
    ),
    FmgeSubject(
      id: 'dermatology',
      name: 'Dermatology',
      shortName: 'Derma',
      faculty: 'Dr. Manish Soni',
      phase: SubjectPhase.clinical,
      weightageMarks: 5,
      colorValue: 0xFFD97706,
      icon: Icons.spa_rounded,
      keywords: ['dermatology', 'derma', 'skin', 'leprosy', 'std', 'eczema', 'psoriasis'],
    ),
    FmgeSubject(
      id: 'psychiatry',
      name: 'Psychiatry',
      shortName: 'Psych',
      faculty: 'Dr. Ankit Goel',
      phase: SubjectPhase.clinical,
      weightageMarks: 5,
      colorValue: 0xFF9333EA,
      icon: Icons.psychology_rounded,
      keywords: ['psychiatry', 'psych', 'schizophrenia', 'depression', 'bipolar', 'ocd'],
    ),
    FmgeSubject(
      id: 'radiology',
      name: 'Radiology',
      shortName: 'Radio',
      faculty: 'Dr. Nikita Nanwani',
      phase: SubjectPhase.clinical,
      weightageMarks: 5,
      colorValue: 0xFF334155,
      icon: Icons.monitor_heart_rounded,
      keywords: ['radiology', 'radio', 'xray', 'ct', 'mri', 'ultrasound'],
    ),
    FmgeSubject(
      id: 'anesthesia',
      name: 'Anesthesia',
      shortName: 'Anesth',
      faculty: 'Dr. Rajeshwari',
      phase: SubjectPhase.clinical,
      weightageMarks: 5,
      colorValue: 0xFF0D9488,
      icon: Icons.air_rounded,
      keywords: ['anesthesia', 'anaesthesia', 'anesth', 'airway', 'propofol', 'spinal'],
    ),
  ];

  static FmgeSubject subjectById(String id) {
    return subjects.firstWhere(
      (s) => s.id == id,
      orElse: () => subjects.first,
    );
  }

  static String detectSubjectIdFromPath(String filePath) {
    final normalized = filePath.toLowerCase();
    for (final subject in subjects) {
      for (final kw in subject.keywords) {
        if (normalized.contains(kw)) {
          return subject.id;
        }
      }
    }
    return 'medicine';
  }

  static const List<VideoLecture> starterLectures = [
    VideoLecture(
      id: 'lec_anat_1',
      subjectId: 'anatomy',
      chapter: 'Upper Limb & Neuroanatomy',
      title: 'Brachial Plexus & Erb vs Klumpke Palsy',
      faculty: 'Dr. Rajesh Kaushal',
      durationMinutes: 42,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      isHighYield: true,
      tags: ['PYQ Heavy', 'Clinical Sign'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_physio_1',
      subjectId: 'physiology',
      chapter: 'Cardiovascular Physiology',
      title: 'Cardiac Cycle & JVP Waveforms',
      faculty: 'Dr. Soumen Manna',
      durationMinutes: 38,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      isHighYield: true,
      tags: ['High Yield'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_biochem_1',
      subjectId: 'biochemistry',
      chapter: 'Carbohydrate Metabolism',
      title: 'Glycogen Storage Diseases & Rate Limiting Enzymes',
      faculty: 'Dr. C. Shanmugapriya',
      durationMinutes: 36,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      isHighYield: true,
      tags: ['Must Know'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_patho_1',
      subjectId: 'pathology',
      chapter: 'Hematology',
      title: 'Microcytic Anemias & Bone Marrow Findings',
      faculty: 'Dr. Sparsh Gupta',
      durationMinutes: 45,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vX,
      isHighYield: true,
      tags: ['FMGE Classic'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_pharma_1',
      subjectId: 'pharmacology',
      chapter: 'Autonomic Nervous System',
      title: 'Cholinergic Crisis vs Myasthenic Crisis & Antidotes',
      faculty: 'Dr. Gobind Rai Garg',
      durationMinutes: 40,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vX,
      isHighYield: true,
      tags: ['PYQ Heavy'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_micro_1',
      subjectId: 'microbiology',
      chapter: 'Bacteriology',
      title: 'Gram Positive Cocci & Selective Media',
      faculty: 'Dr. Preeti Sharma',
      durationMinutes: 44,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vX,
      isHighYield: true,
      tags: ['Image Based'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_psm_1',
      subjectId: 'psm',
      chapter: 'Epidemiology & Biostatistics',
      title: 'Sensitivity, Specificity, PPV & Study Designs',
      faculty: 'Dr. Neha Taneja',
      durationMinutes: 48,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vXI,
      isHighYield: true,
      tags: ['30 Marks Subject'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_med_1',
      subjectId: 'medicine',
      chapter: 'Cardiology',
      title: 'ECG Approach: STEMI, Hyperkalemia & AV Blocks',
      faculty: 'Dr. Deepak Marwah',
      durationMinutes: 52,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vXI,
      isHighYield: true,
      tags: ['33 Marks Subject'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_surg_1',
      subjectId: 'surgery',
      chapter: 'ATLS & Trauma',
      title: 'Pneumothorax, Cardiac Tamponade & Shock Management',
      faculty: 'Dr. Pritesh Singh',
      durationMinutes: 46,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vXI,
      isHighYield: true,
      tags: ['32 Marks Subject'],
      orderIndex: 1,
    ),
    VideoLecture(
      id: 'lec_obgyn_1',
      subjectId: 'obgyn',
      chapter: 'Obstetrics',
      title: 'PPH Management, Bishop Score & Partograph',
      faculty: 'Dr. Prassan Vij',
      durationMinutes: 44,
      sourceType: VideoSourceType.placeholder,
      sourcePath: '',
      edition: PrepLadderEdition.vXI,
      isHighYield: true,
      tags: ['30 Marks Subject'],
      orderIndex: 1,
    ),
  ];

  static const List<McqQuestion> questions = [
    McqQuestion(
      id: 'q_anat_1',
      subjectId: 'anatomy',
      topic: 'Upper Limb Nerves',
      stem:
          'A motorcyclist falls on the point of the shoulder with forcible separation of the neck and shoulder. On examination, the arm hangs adducted and medially rotated with the forearm pronated ("waiter\'s tip" deformity). Which nerve roots are injured?',
      options: [
        'C5 and C6',
        'C7 and C8',
        'C8 and T1',
        'C4 and C5',
      ],
      correctIndex: 0,
      explanation:
          'Erb-Duchenne palsy results from injury to the upper trunk of the brachial plexus (C5, C6 roots — Erb\'s point). Loss of supraspinatus, infraspinatus, deltoid, biceps, and brachioradialis produces the classic waiter\'s tip position.',
      pearl:
          'Erb\'s point is the meeting of 6 nerves: C5, C6, suprascapular nerve, nerve to subclavius, and anterior + posterior divisions of the upper trunk.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2024',
      peerCorrectPercent: 84,
    ),
    McqQuestion(
      id: 'q_anat_2',
      subjectId: 'anatomy',
      topic: 'Cranial Nerves',
      stem:
          'Following thyroidectomy, a patient develops hoarseness of voice and inability to abduct the vocal cord on the affected side. Which muscle is responsible for abduction of the vocal cords?',
      options: [
        'Lateral cricoarytenoid',
        'Posterior cricoarytenoid',
        'Cricothyroid',
        'Thyroarytenoid',
      ],
      correctIndex: 1,
      explanation:
          'The posterior cricoarytenoid (PCA) is the ONLY abductor of the vocal cords ("Safety muscle of the larynx") and is supplied by the recurrent laryngeal nerve.',
      pearl:
          'Cricothyroid is the ONLY laryngeal muscle supplied by the external laryngeal nerve and acts as a tensor of the vocal cords.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jul 2023',
      peerCorrectPercent: 89,
    ),
    McqQuestion(
      id: 'q_physio_1',
      subjectId: 'physiology',
      topic: 'Cardiac Cycle',
      stem:
          'A patient with severe tricuspid regurgitation is examined for jugular venous pulse (JVP). Which wave becomes markedly prominent ("giant" wave) on the JVP tracing?',
      options: [
        'a wave',
        'c-v wave (merged)',
        'x descent',
        'y descent',
      ],
      correctIndex: 1,
      explanation:
          'In tricuspid regurgitation, blood regurgitates into the right atrium during ventricular systole, obliterating the x descent and creating a giant c-v systolic wave.',
      pearl:
          'Cannon a waves occur in complete heart block (atria contracting against a closed tricuspid valve); absent a wave occurs in atrial fibrillation.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 72,
    ),
    McqQuestion(
      id: 'q_physio_2',
      subjectId: 'physiology',
      topic: 'Renal Physiology',
      stem:
          'In the nephron, which segment is responsible for the maximum percentage reabsorption of filtered sodium and water (~65–70%) under normal physiological conditions?',
      options: [
        'Proximal convoluted tubule',
        'Thick ascending limb of Loop of Henle',
        'Distal convoluted tubule',
        'Collecting duct',
      ],
      correctIndex: 0,
      explanation:
          'The proximal convoluted tubule (PCT) reabsorbs ~65% of filtered Na+, water, Cl-, and 100% of glucose and amino acids iso-osmotically.',
      pearl:
          'Thick ascending limb is the diluting segment (impermeable to water) and the site of action of loop diuretics (NKCC2 cotransporter).',
      difficulty: McqDifficulty.easy,
      isPyq: false,
      peerCorrectPercent: 86,
    ),
    McqQuestion(
      id: 'q_biochem_1',
      subjectId: 'biochemistry',
      topic: 'Glycogen Storage Disorders',
      stem:
          'A 6-month-old infant presents with fasting hypoglycemia, lactic acidosis, hyperuricemia, hyperlipidemia, and massive hepatomegaly. Liver biopsy shows normal glycogen structure with elevated glycogen content. What is the deficient enzyme?',
      options: [
        'Muscle phosphorylase',
        'Glucose-6-phosphatase',
        'Alpha-1,4-glucosidase (acid maltase)',
        'Debranching enzyme',
      ],
      correctIndex: 1,
      explanation:
          'Von Gierke disease (Type I GSD) is caused by glucose-6-phosphatase deficiency. Because both gluconeogenesis and glycogenolysis depend on G6Pase to release free glucose, severe fasting hypoglycemia and lactic acidosis occur.',
      pearl:
          'Pompe disease (Type II) affects heart + skeletal muscle ("floppy baby + cardiomegaly") due to lysosomal acid maltase deficiency.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Dec 2023',
      peerCorrectPercent: 78,
    ),
    McqQuestion(
      id: 'q_biochem_2',
      subjectId: 'biochemistry',
      topic: 'Vitamins & Cofactors',
      stem:
          'A patient with chronic alcoholism presents with confusion, ophthalmoplegia, and ataxia. Before administering intravenous dextrose, which vitamin must be given to prevent precipitation of encephalopathy?',
      options: [
        'Vitamin B6 (Pyridoxine)',
        'Vitamin B1 (Thiamine)',
        'Vitamin B3 (Niacin)',
        'Vitamin B12 (Cobalamin)',
      ],
      correctIndex: 1,
      explanation:
          'Wernicke encephalopathy (Confusion, Ophthalmoplegia, Ataxia) is due to thiamine (B1) deficiency. Giving glucose before thiamine depletes remaining TPP needed for pyruvate dehydrogenase and alpha-ketoglutarate dehydrogenase.',
      pearl:
          'RBC transketolase activity is the best functional test for thiamine status.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jul 2024',
      peerCorrectPercent: 92,
    ),
    McqQuestion(
      id: 'q_patho_1',
      subjectId: 'pathology',
      topic: 'Hematology',
      stem:
          'A 28-year-old woman presents with fatigue, spoon-shaped nails, and dysphagia. Peripheral smear reveals microcytic hypochromic RBCs with pencil cells. Which of the following laboratory findings is expected?',
      options: [
        'Increased serum ferritin and decreased TIBC',
        'Decreased serum ferritin and increased TIBC',
        'Normal serum iron and increased ferritin',
        'Increased serum iron and decreased TIBC',
      ],
      correctIndex: 1,
      explanation:
          'This is Plummer-Vinson syndrome secondary to severe iron deficiency anemia. Iron deficiency shows low serum ferritin, low serum iron, high TIBC, and high RDW.',
      pearl:
          'Anemia of chronic disease shows HIGH ferritin and LOW TIBC (hepcidin blocks ferroportin).',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 85,
    ),
    McqQuestion(
      id: 'q_patho_2',
      subjectId: 'pathology',
      topic: 'Neoplasia & Lymphoma',
      stem:
          'A young adult presents with painless cervical lymphadenopathy and B symptoms (fever, night sweats, weight loss). Lymph node biopsy demonstrates large binucleate cells with prominent eosinophilic nucleoli ("owl-eye" appearance) positive for CD15 and CD30. What is the diagnosis?',
      options: [
        'Burkitt lymphoma',
        'Classical Hodgkin lymphoma',
        'Follicular lymphoma',
        'Diffuse large B-cell lymphoma',
      ],
      correctIndex: 1,
      explanation:
          'Reed-Sternberg cells (CD15+, CD30+, PAX5+) with owl-eye nucleoli are pathognomonic for Classical Hodgkin lymphoma. Nodular sclerosis is the most common subtype overall.',
      pearl:
          'Lymphocyte-predominant Hodgkin lymphoma has "popcorn cells" and is CD20+, CD15-, CD30-.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2024',
      peerCorrectPercent: 88,
    ),
    McqQuestion(
      id: 'q_pharma_1',
      subjectId: 'pharmacology',
      topic: 'Toxicology & Antidotes',
      stem:
          'A farmer is brought to the emergency department with pinpoint pupils, profuse salivation, bronchorrhea, fasciculations, and bradycardia after pesticide exposure. After securing the airway and giving atropine, which drug should be added to regenerate acetylcholinesterase?',
      options: [
        'Physostigmine',
        'Pralidoxime (2-PAM)',
        'Flumazenil',
        'N-acetylcysteine',
      ],
      correctIndex: 1,
      explanation:
          'Organophosphate poisoning causes irreversible inhibition of acetylcholinesterase. Atropine reverses muscarinic symptoms, while pralidoxime (2-PAM) reactivates the enzyme before "aging" occurs and reverses nicotinic weakness.',
      pearl:
          'Do NOT give pralidoxime in carbamate poisoning (reversible inhibition); atropine alone suffices.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jul 2024',
      peerCorrectPercent: 87,
    ),
    McqQuestion(
      id: 'q_pharma_2',
      subjectId: 'pharmacology',
      topic: 'Cardiovascular Drugs',
      stem:
          'A patient started on an antihypertensive develops a persistent dry cough and is switched to another class. Which mechanism explains why the original drug caused the cough?',
      options: [
        'Increased nitric oxide synthesis',
        'Accumulation of bradykinin in the airways',
        'Selective AT1 receptor blockade',
        'Direct beta-2 receptor antagonism',
      ],
      correctIndex: 1,
      explanation:
          'ACE inhibitors block angiotensin-converting enzyme (kininase II), which normally degrades bradykinin. Accumulated bradykinin causes dry cough and angioedema. Switching to an ARB (AT1 blocker) avoids this.',
      pearl:
          'Both ACE inhibitors and ARBs are contraindicated in pregnancy (fetal renal dysplasia) and bilateral renal artery stenosis.',
      difficulty: McqDifficulty.easy,
      isPyq: false,
      peerCorrectPercent: 90,
    ),
    McqQuestion(
      id: 'q_micro_1',
      subjectId: 'microbiology',
      topic: 'Bacteriology',
      stem:
          'A newborn develops meningitis. CSF culture on blood agar shows narrow beta-hemolysis, catalase-negative Gram-positive cocci that are bacitracin-resistant and CAMP test positive. Identify the organism:',
      options: [
        'Streptococcus pyogenes',
        'Streptococcus agalactiae (Group B)',
        'Streptococcus pneumoniae',
        'Listeria monocytogenes',
      ],
      correctIndex: 1,
      explanation:
          'Streptococcus agalactiae (Group B Strep) is a major cause of neonatal sepsis and meningitis. It is beta-hemolytic, bacitracin-resistant, hippurate hydrolysis positive, and CAMP test positive.',
      pearl:
          'Intrapartum IV penicillin/ampicillin prophylaxis is given to GBS-colonized mothers at 35–37 weeks.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 74,
    ),
    McqQuestion(
      id: 'q_micro_2',
      subjectId: 'microbiology',
      topic: 'Mycology',
      stem:
          'An HIV-positive patient with CD4 count <100/mm3 presents with headache, neck stiffness, and photophobia. India ink staining of CSF reveals encapsulated budding yeast. What is the gold standard culture medium for this organism?',
      options: [
        'Sabouraud dextrose agar with cycloheximide',
        'Niger seed agar (Birdseed agar)',
        'LJ medium',
        'TCBS agar',
      ],
      correctIndex: 1,
      explanation:
          'Cryptococcus neoformans produces brown/black colonies on Niger seed (birdseed) agar due to phenoloxidase enzyme. Note that cycloheximide inhibits Cryptococcus.',
      pearl:
          'CrAg (Cryptococcal antigen) lateral flow assay has the highest sensitivity (>99%) for diagnosis.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Dec 2023',
      peerCorrectPercent: 76,
    ),
    McqQuestion(
      id: 'q_fmt_1',
      subjectId: 'forensic',
      topic: 'Forensic Thanatology',
      stem:
          'During an autopsy, rigor mortis is found to be well established across the jaw, neck, upper limbs, and lower limbs. What is the approximate post-mortem interval in a tropical climate?',
      options: [
        '1 to 2 hours',
        '3 to 4 hours',
        '12 to 24 hours',
        '48 to 72 hours',
      ],
      correctIndex: 2,
      explanation:
          'Rigor mortis starts in 1–2 hours (eyelids/jaw), takes ~12 hours to develop completely across the body, persists for ~12 hours (12–24 hours window), and passes off in the next 12 hours (Rule of 12).',
      pearl:
          'Order of appearance and disappearance follows Nysten\'s rule (proximal to distal / head to toe).',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jul 2023',
      peerCorrectPercent: 81,
    ),
    McqQuestion(
      id: 'q_psm_1',
      subjectId: 'psm',
      topic: 'Screening Tests',
      stem:
          'A new rapid screening test for dengue is introduced in a high-prevalence endemic zone during monsoon versus a low-prevalence non-endemic zone. Which parameter changes significantly when disease prevalence increases?',
      options: [
        'Sensitivity',
        'Specificity',
        'Positive Predictive Value (PPV)',
        'Likelihood Ratio Positive',
      ],
      correctIndex: 2,
      explanation:
          'Sensitivity and specificity are intrinsic properties of a test and do NOT vary with prevalence. PPV increases directly with prevalence, while NPV decreases as prevalence increases.',
      pearl:
          'Remember: "P for Prevalence, P for Predictive Value". Sensitivity rules OUT (SnNout), Specificity rules IN (SpPin).',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2024',
      peerCorrectPercent: 83,
    ),
    McqQuestion(
      id: 'q_psm_2',
      subjectId: 'psm',
      topic: 'Biostatistics',
      stem:
          'To compare the mean systolic blood pressure among three independent groups (Control, Drug A, Drug B), which statistical test is most appropriate assuming normal distribution?',
      options: [
        'Chi-square test',
        'Paired t-test',
        'One-way ANOVA',
        'Mann-Whitney U test',
      ],
      correctIndex: 2,
      explanation:
          'One-way ANOVA compares means across 3 or more independent groups with continuous normally distributed data. Unpaired t-test compares 2 independent groups; Chi-square compares proportions.',
      pearl:
          'Non-parametric equivalent of One-way ANOVA is the Kruskal-Wallis test.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Jul 2024',
      peerCorrectPercent: 79,
    ),
    McqQuestion(
      id: 'q_med_1',
      subjectId: 'medicine',
      topic: 'Electrolytes & ECG',
      stem:
          'A chronic kidney disease patient misses dialysis and presents with muscle weakness. ECG shows tall, peaked T waves, widened QRS complex, and flattened P waves. What is the immediate first-line drug to stabilize the cardiac membrane?',
      options: [
        'IV Insulin with 50% Dextrose',
        'IV Calcium gluconate 10%',
        'Nebulized Salbutamol',
        'Oral Sodium polystyrene sulfonate',
      ],
      correctIndex: 1,
      explanation:
          'In severe hyperkalemia with ECG changes, IV 10% Calcium gluconate is given FIRST to stabilize the myocardial cell membrane within 1–3 minutes (does not lower serum K+). Insulin+dextrose and salbutamol shift K+ intracellularly.',
      pearl:
          'Sequence of hyperkalemia ECG changes: Tall peaked T waves -> Prolonged PR / Flat P -> Widened QRS -> Sine wave -> VF/Asystole.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 91,
    ),
    McqQuestion(
      id: 'q_med_2',
      subjectId: 'medicine',
      topic: 'Endocrinology',
      stem:
          'A young female presents with palpitations, weight loss, heat intolerance, and exophthalmos. Laboratory tests show suppressed TSH (<0.01 mIU/L) and elevated free T4. Which antibody is diagnostic of this condition?',
      options: [
        'Anti-TPO antibody alone',
        'TSH receptor stimulating antibody (TRAb)',
        'Anti-thyroglobulin antibody',
        'Anti-GAD65 antibody',
      ],
      correctIndex: 1,
      explanation:
          'Graves disease is caused by TSH receptor-stimulating immunoglobulins (TRAb / TSI), causing diffuse toxic goiter, Graves ophthalmopathy, and pretibial myxedema.',
      pearl:
          'Propylthiouracil (PTU) is preferred over methimazole in the 1st trimester of pregnancy and in thyroid storm (inhibits peripheral T4 -> T3 conversion).',
      difficulty: McqDifficulty.easy,
      isPyq: false,
      peerCorrectPercent: 84,
    ),
    McqQuestion(
      id: 'q_surg_1',
      subjectId: 'surgery',
      topic: 'Trauma & Thoracic',
      stem:
          'A road traffic accident victim arrives with severe dyspnea, hypotension, distended neck veins, absent breath sounds on the right hemithorax, and tracheal deviation to the left. What is the immediate next step in management?',
      options: [
        'Order an urgent chest X-ray',
        'Immediate needle decompression in the 2nd ICS (or 4th/5th ICS anterior-midaxillary in adults)',
        'Endotracheal intubation first',
        'Pericardiocentesis',
      ],
      correctIndex: 1,
      explanation:
          'Tension pneumothorax is a CLINICAL diagnosis — NEVER delay treatment for a chest X-ray! Immediate needle thoracostomy followed by tube thoracostomy (intercostal chest drain) is life-saving.',
      pearl:
          'Beck\'s triad (Hypotension, JVD, Muffled heart sounds) with equal breath sounds points to Cardiac Tamponade instead.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2024',
      peerCorrectPercent: 93,
    ),
    McqQuestion(
      id: 'q_surg_2',
      subjectId: 'surgery',
      topic: 'Hepatobiliary',
      stem:
          'A 45-year-old woman presents with right upper quadrant pain, high fever with chills, and jaundice. What is this clinical triad called, and what is the most likely diagnosis?',
      options: [
        'Reynolds pentad — Acute cholecystitis',
        'Charcot triad — Acute ascending cholangitis',
        'Virchow triad — Budd-Chiari syndrome',
        'Cushing triad — Hepatocellular carcinoma',
      ],
      correctIndex: 1,
      explanation:
          'Charcot triad = Fever with chills + Jaundice + RUQ pain, characteristic of acute cholangitis. Adding altered mental status + hypotension forms Reynolds pentad.',
      pearl:
          'Urgent biliary decompression via ERCP + broad-spectrum IV antibiotics is the definitive management.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jul 2023',
      peerCorrectPercent: 90,
    ),
    McqQuestion(
      id: 'q_obgyn_1',
      subjectId: 'obgyn',
      topic: 'Obstetric Emergencies',
      stem:
          'A woman at 34 weeks gestation presents with sudden-onset severe abdominal pain, dark vaginal bleeding, and a tense, tender, woody-hard uterus. Fetal heart sounds are absent. What is the most likely diagnosis?',
      options: [
        'Placenta previa',
        'Abruptio placentae',
        'Vasa previa',
        'Uterine rupture',
      ],
      correctIndex: 1,
      explanation:
          'Abruptio placentae presents with painful dark bleeding, tense/tender uterus, and fetal distress/demise (often associated with gestational hypertension/preeclampsia). Placenta previa presents with painless bright-red bleeding.',
      pearl:
          'Couvelaire uterus (uteroplacental apoplexy) is a complication of severe concealed abruption.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 89,
    ),
    McqQuestion(
      id: 'q_peds_1',
      subjectId: 'pediatrics',
      topic: 'Developmental Milestones',
      stem:
          'During a well-baby clinic visit, a child can build a tower of 6 cubes, run well, turn pages of a book one at a time, and speak in 2–3 word sentences. What is the most likely developmental age?',
      options: [
        '12 months',
        '15 months',
        '18 months',
        '24 months',
      ],
      correctIndex: 3,
      explanation:
          'At 24 months (2 years), a toddler builds a tower of 6–7 cubes, runs, turns pages singly, and forms 2–3 word sentences. (Tower of 2 cubes = 15 mo, 3 cubes = 18 mo, 9 cubes = 3 yrs).',
      pearl:
          'Pincer grasp matures at 9–10 months; social smile appears at 2 months.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Jul 2024',
      peerCorrectPercent: 75,
    ),
    McqQuestion(
      id: 'q_ophthal_1',
      subjectId: 'ophthalmology',
      topic: 'Glaucoma',
      stem:
          'A 60-year-old hypermetropic woman presents in the evening with severe unilateral eye pain, headache, vomiting, halos around lights, and a mid-dilated fixed pupil with stony-hard globe. Which drug is CONTRAINDICATED?',
      options: [
        'IV Mannitol',
        'Oral Acetazolamide',
        'Topical Pilocarpine',
        'Topical Atropine',
      ],
      correctIndex: 3,
      explanation:
          'This is acute angle-closure glaucoma. Atropine causes mydriasis and further crowds the iridocorneal angle, worsening angle closure! Treatment uses IV mannitol, acetazolamide, timolol, and pilocarpine.',
      pearl:
          'Definitive treatment for acute angle-closure glaucoma is Nd:YAG laser peripheral iridotomy (in both eyes).',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2023',
      peerCorrectPercent: 86,
    ),
    McqQuestion(
      id: 'q_ent_1',
      subjectId: 'ent',
      topic: 'Otology & Tuning Fork Tests',
      stem:
          'A patient complains of progressive bilateral hearing loss that improves in noisy surroundings (paracusis Willisii). Otoscopy shows normal tympanic membrane with Flamingo-pink tinge (Schwartze sign). What will Rinne and Weber tests show if the right ear is more affected?',
      options: [
        'Rinne positive bilaterally; Weber lateralized to left',
        'Rinne negative on right; Weber lateralized to right',
        'Rinne negative on right; Weber lateralized to left',
        'Rinne positive on right; Weber lateralized to right',
      ],
      correctIndex: 1,
      explanation:
          'Otosclerosis causes conductive hearing loss (stapes fixation). Conductive loss gives a Rinne NEGATIVE (BC > AC) and Weber lateralized to the affected (worse) ear.',
      pearl:
          'Carhart notch is a classic dip at 2000 Hz on bone conduction audiometry in otosclerosis.',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Jul 2024',
      peerCorrectPercent: 77,
    ),
    McqQuestion(
      id: 'q_ortho_1',
      subjectId: 'orthopedics',
      topic: 'Upper Limb Fractures',
      stem:
          'A child falls on an outstretched hand and presents with severe elbow pain and swelling. Posterior fat pad sign is visible on lateral X-ray. Which nerve is most commonly injured in a supracondylar fracture of the humerus?',
      options: [
        'Radial nerve',
        'Anterior interosseous nerve (branch of median nerve)',
        'Ulnar nerve',
        'Axillary nerve',
      ],
      correctIndex: 1,
      explanation:
          'In extension-type supracondylar humerus fractures in children, the Anterior Interosseous Nerve (AIN — branch of median nerve) is the most commonly injured nerve (inability to make the "OK" sign).',
      pearl:
          'In shaft of humerus fractures (Holstein-Lewis), the radial nerve is most commonly injured (wrist drop).',
      difficulty: McqDifficulty.moderate,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 73,
    ),
    McqQuestion(
      id: 'q_derma_1',
      subjectId: 'dermatology',
      topic: 'Papulosquamous Disorders',
      stem:
          'A young man presents with well-demarcated erythematous plaques topped with silvery-white micaceous scales over the extensor aspects of elbows and knees. Scraping the scales reveals pinpoint bleeding spots. What is this sign called?',
      options: [
        'Nikolsky sign',
        'Auspitz sign',
        'Darier sign',
        'Koebner phenomenon',
      ],
      correctIndex: 1,
      explanation:
          'Auspitz sign (pinpoint bleeding on removal of silvery scales due to suprapapillary thinning) is classic for plaque psoriasis. Nikolsky sign is seen in pemphigus vulgaris and SSSS.',
      pearl:
          'Munro microabscesses (neutrophils in stratum corneum) are characteristic histological features of psoriasis.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2024',
      peerCorrectPercent: 91,
    ),
    McqQuestion(
      id: 'q_psych_1',
      subjectId: 'psychiatry',
      topic: 'Psychopharmacology',
      stem:
          'A patient with bipolar I disorder stabilized on lithium develops tremors, polyuria, and hypothyroidism. Which medication prescribed for joint pain can dangerously precipitate lithium toxicity?',
      options: [
        'Acetaminophen',
        'Ibuprofen (NSAIDs)',
        'Vitamin D',
        'Calcium carbonate',
      ],
      correctIndex: 1,
      explanation:
          'NSAIDs (like ibuprofen), thiazide diuretics, and ACE inhibitors decrease renal clearance of lithium and raise serum lithium levels into the toxic range (>1.5 mEq/L).',
      pearl:
          'Lithium causes Ebstein anomaly in pregnancy and nephrogenic diabetes insipidus.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jul 2023',
      peerCorrectPercent: 85,
    ),
    McqQuestion(
      id: 'q_radio_1',
      subjectId: 'radiology',
      topic: 'Neuroradiology',
      stem:
          'A patient suffers head trauma with a brief loss of consciousness, recovers completely ("lucid interval"), and then deteriorates rapidly. Non-contrast CT head shows a hyperdense biconvex (lens-shaped) collection that does NOT cross suture lines. Diagnosis?',
      options: [
        'Subdural hematoma',
        'Extradural (epidural) hematoma',
        'Subarachnoid hemorrhage',
        'Intraventricular hemorrhage',
      ],
      correctIndex: 1,
      explanation:
          'Extradural hematoma (middle meningeal artery rupture) appears as a biconvex/lentiform hyperdensity bounded by cranial sutures. Subdural hematoma (bridging veins) is crescent-shaped and crosses sutures.',
      pearl:
          'Lucid interval is classic for epidural hematoma; talk-and-die syndrome.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Jan 2024',
      peerCorrectPercent: 94,
    ),
    McqQuestion(
      id: 'q_anesth_1',
      subjectId: 'anesthesia',
      topic: 'Inhalational & Intravenous Agents',
      stem:
          'After receiving succinylcholine and halothane during induction, a patient develops sudden masseter muscle rigidity, rapidly rising end-tidal CO2, hyperthermia (41°C), and tachycardia. What is the specific life-saving treatment?',
      options: [
        'IV Dantrolene',
        'IV Neostigmine',
        'IV Midazolam',
        'IV Atropine',
      ],
      correctIndex: 0,
      explanation:
          'Malignant hyperthermia (RYR1 mutation triggered by succinylcholine/volatile anesthetics) causes massive Ca2+ release from the sarcoplasmic reticulum. Earliest sign is rising EtCO2. Specific antidote: IV Dantrolene.',
      pearl:
          'Stop the triggering agent immediately, hyperventilate with 100% O2, give IV Dantrolene, and cool the patient.',
      difficulty: McqDifficulty.easy,
      isPyq: true,
      pyqTag: 'FMGE Dec 2024',
      peerCorrectPercent: 92,
    ),
  ];

  static final List<MockTest> mockTests = [
    MockTest(
      id: 'gt_fmge_1',
      title: 'FMGE Grand Test — Full High-Yield Mock',
      subtitle: 'All 19 Subjects • Mixed Clinical Vignettes & PYQs',
      category: TestCategory.grand,
      durationMinutes: 45,
      questionIds: questions.map((q) => q.id).toList(),
    ),
    MockTest(
      id: 'pyq_recall_2024',
      title: 'FMGE 2024 Recall Mega Test',
      subtitle: 'High-repeat FMGE Jan / Jul / Dec Recall Questions',
      category: TestCategory.pyq,
      durationMinutes: 30,
      questionIds:
          questions.where((q) => q.isPyq).map((q) => q.id).toList(),
    ),
    MockTest(
      id: 'sub_pre_para',
      title: 'Pre & Para-Clinical Rapid Assessment',
      subtitle: 'Anatomy, Physiology, Biochem, Patho, Pharma, Micro, FMT',
      category: TestCategory.subject,
      durationMinutes: 20,
      questionIds: questions
          .where((q) {
            final s = subjectById(q.subjectId);
            return s.phase != SubjectPhase.clinical;
          })
          .map((q) => q.id)
          .toList(),
    ),
    MockTest(
      id: 'sub_clinical_core',
      title: 'Clinical Core High-Weightage Test',
      subtitle: 'PSM, Medicine, Surgery, OBGYN, Peds & Short Subjects',
      category: TestCategory.subject,
      durationMinutes: 25,
      questionIds: questions
          .where((q) => subjectById(q.subjectId).phase == SubjectPhase.clinical)
          .map((q) => q.id)
          .toList(),
    ),
  ];

  static const List<TreasureCard> treasures = [
    TreasureCard(
      id: 'tr_pharma_antidotes',
      subjectId: 'pharmacology',
      title: 'Must-Know Emergency Antidotes',
      category: 'High-Yield Table',
      mnemonic: 'NAPQI -> NAC | Iron -> Deferoxamine | Beta-blocker -> Glucagon',
      summaryPoints: [
        'Organophosphates: Atropine (muscarinic) + Pralidoxime (nicotinic)',
        'Paracetamol (Acetaminophen): N-Acetylcysteine (replenishes glutathione)',
        'Heparin: Protamine sulfate | Warfarin: Vitamin K + FFP/PCC',
        'Methanol / Ethylene glycol: Fomepizole (or Ethanol)',
      ],
      tableRows: [
        ['Toxin / Drug', 'Specific Antidote'],
        ['Opioids', 'Naloxone'],
        ['Benzodiazepines', 'Flumazenil'],
        ['Cyanide', 'Hydroxocobalamin / Nitrite + Thiosulfate'],
        ['Digoxin', 'Digibind (Digoxin immune Fab)'],
        ['Magnesium sulfate', 'Calcium gluconate'],
      ],
      isCustom: false,
    ),
    TreasureCard(
      id: 'tr_psm_screening',
      subjectId: 'psm',
      title: '2x2 Contingency Table & Epidemiological Formulas',
      category: 'Formula Sheet',
      mnemonic: 'SnNout (Sensitivity rules out) • SpPin (Specificity rules in)',
      summaryPoints: [
        'Sensitivity = TP / (TP + FN) — ability to detect true positives',
        'Specificity = TN / (TN + FP) — ability to exclude true negatives',
        'PPV = TP / (TP + FP) — increases as prevalence increases',
        'NPV = TN / (TN + FN) — decreases as prevalence increases',
      ],
      tableRows: [
        ['Study Design', 'Measure of Association'],
        ['Cohort Study', 'Relative Risk (RR), Attributable Risk'],
        ['Case-Control Study', 'Odds Ratio (OR)'],
        ['Cross-Sectional', 'Prevalence'],
      ],
      isCustom: false,
    ),
    TreasureCard(
      id: 'tr_med_triads',
      subjectId: 'medicine',
      title: 'Classic Clinical Triads & Pentads',
      category: 'Rapid Revision',
      mnemonic: 'Beck = Heart • Cushing = Brain • Charcot = Biliary',
      summaryPoints: [
        'Beck Triad (Cardiac Tamponade): Hypotension + JVD + Muffled heart sounds',
        'Cushing Triad (Raised ICP): Hypertension (wide pulse pressure) + Bradycardia + Irregular respiration',
        'Charcot Triad (Cholangitis): Fever with chills + RUQ pain + Jaundice',
        'Virchow Triad (Thrombosis): Stasis + Endothelial injury + Hypercoagulability',
        'Wernicke Encephalopathy: Confusion + Ophthalmoplegia + Ataxia',
      ],
      isCustom: false,
    ),
    TreasureCard(
      id: 'tr_anat_plexus',
      subjectId: 'anatomy',
      title: 'Upper Limb Nerve Lesions at a Glance',
      category: 'Exam Pearl',
      summaryPoints: [
        'Erb Palsy (C5-C6): Waiter\'s tip deformity (abductors & lateral rotators lost)',
        'Klumpke Palsy (C8-T1): Claw hand + Horner syndrome (T1 sympathetic)',
        'Radial Nerve (Spiral groove): Wrist drop, loss of triceps preserved if mid-shaft',
        'Ulnar Nerve (Medial epicondyle): Ulnar paradox — lower lesion = worse clawing',
        'Long Thoracic Nerve (C5,6,7): Winging of scapula (Serratus anterior)',
      ],
      isCustom: false,
    ),
    TreasureCard(
      id: 'tr_obgyn_pph',
      subjectId: 'obgyn',
      title: 'Postpartum Hemorrhage (4 Ts) & Uterotonics',
      category: 'Clinical Protocol',
      mnemonic: '4 Ts: Tone (70%), Trauma (20%), Tissue (10%), Thrombin (<1%)',
      summaryPoints: [
        'Primary PPH: Blood loss >= 500 mL (vaginal) or >= 1000 mL (cesarean) within 24 hours',
        'First-line drug: Oxytocin (IV/IM) + uterine massage',
        'Methylergometrine: CONTRAINDICATED in hypertension / preeclampsia',
        'Carboprost (PGF2alpha): CONTRAINDICATED in bronchial asthma',
      ],
      isCustom: false,
    ),
    TreasureCard(
      id: 'tr_micro_stains',
      subjectId: 'microbiology',
      title: 'Special Stains & Culture Media Summary',
      category: 'High-Yield Table',
      tableRows: [
        ['Organism', 'Special Stain / Culture Medium'],
        ['Mycobacterium tuberculosis', 'Ziehl-Neelsen stain / LJ medium'],
        ['Corynebacterium diphtheriae', 'Albert stain / Potassium tellurite'],
        ['Vibrio cholerae', 'TCBS agar (yellow colonies)'],
        ['Cryptococcus neoformans', 'India ink / Niger seed agar'],
        ['Legionella pneumophila', 'BCYE agar (Buffered charcoal yeast extract)'],
      ],
      summaryPoints: [
        'Acid-fast organisms: Mycobacteria, Nocardia (weakly), Cryptosporidium, Cyclospora, Isospora',
        'Metachromatic granules (Babes-Ernst): C. diphtheriae',
      ],
      isCustom: false,
    ),
  ];
}
