import '../models/app_user.dart';
import '../models/checklist_submission.dart';
import '../models/checklist_template.dart';
import '../models/machine.dart';
import '../models/maintenance_record.dart';
import '../models/manual_doc.dart';
import '../models/spare_part.dart';
import '../models/user_role.dart';

/// Hardcoded sample data so the app can be demoed end-to-end before a
/// real Firebase project is connected. Nothing here is persisted.
const kDemoMode = false;

final demoAdmin = const AppUser(
  uid: 'demo-admin',
  clockingCardId: '0001',
  name: 'Demo Admin',
  role: UserRole.admin,
);

final demoTechnician = const AppUser(
  uid: 'demo-tech',
  clockingCardId: '1234',
  name: 'Demo Technician',
  role: UserRole.technician,
);

final demoOperator = const AppUser(
  uid: 'demo-operator',
  clockingCardId: '5678',
  name: 'Demo Operator',
  role: UserRole.operator,
);

final demoMachines = <Machine>[
  const Machine(
    id: 'm1',
    assetId: 'KNIT-014',
    name: 'Circular Knitting Machine 14',
    brand: 'Mayer & Cie',
    model: 'Relanit 3.2',
    serialNumber: 'MC-2019-00452',
    qrCodeData: 'RTK-MACHINE-DEMO-1',
  ),
  const Machine(
    id: 'm2',
    assetId: 'DYE-07',
    name: 'Jet Dyeing Machine 7',
    brand: 'Thies',
    model: 'eco-soft',
    serialNumber: 'TH-2021-00981',
    qrCodeData: 'RTK-MACHINE-DEMO-2',
  ),
  const Machine(
    id: 'm3',
    assetId: 'CUT-02',
    name: 'Automatic Cutting Table 2',
    brand: 'Lectra',
    model: 'Vector iX9',
    serialNumber: 'LC-2022-00117',
    department: 'Cutting',
    location: 'Cutting Room, Bay 2',
    qrCodeData: 'RTK-MACHINE-DEMO-3',
  ),
  const Machine(
    id: 'm4',
    assetId: 'CUT-01',
    name: 'Bullmer Autocutter',
    brand: 'Bullmer',
    model: 'Premiumcut S',
    serialNumber: 'BM-2020-00234',
    department: 'Cutting',
    location: 'Cutting Room, Bay 1',
    description: 'Automated fabric cutting system for the cutting department.',
    qrCodeData: 'RTK-MACHINE-DEMO-4',
  ),
  const Machine(
    id: 'm5',
    assetId: 'STN-05',
    name: 'Stenter Heat-Setting Machine 5',
    brand: 'Monforts',
    model: 'Montex 6500',
    serialNumber: 'MF-2018-00763',
    department: 'Finishing',
    location: 'Finishing Hall, Line 3',
    description:
        'Stenter frame used for heat-setting and width-fixing knitted fabric after dyeing, before it goes to cutting.',
    qrCodeData: 'RTK-MACHINE-DEMO-5',
  ),
  const Machine(
    id: 'm6',
    assetId: 'SPR-01',
    name: 'Bullmer Autospreader',
    brand: 'Bullmer',
    model: 'Premiumspreader',
    serialNumber: 'BM-2020-00235',
    department: 'Cutting',
    location: 'Cutting Room, Bay 1',
    description: 'Automated fabric spreading machine feeding the Bullmer autocutter.',
    qrCodeData: 'RTK-MACHINE-DEMO-6',
  ),
  const Machine(
    id: 'm7',
    assetId: 'BND-01',
    name: 'Binding Pissani',
    brand: 'Pissani',
    model: 'Binding Unit',
    serialNumber: 'PS-2019-00112',
    department: 'Binding',
    location: 'Cutting Room, Bay 3',
    description: 'Fabric roll binding/tensioning machine.',
    qrCodeData: 'RTK-MACHINE-DEMO-7',
  ),
];

final demoSpareParts = <SparePart>[
  const SparePart(
    id: 'p1',
    machineId: 'm1',
    name: 'Needle set (cylinder)',
    itemId: 'SP-0021',
    manufacturerRef: 'MC-NDL-32G',
  ),
  const SparePart(
    id: 'p2',
    machineId: 'm1',
    name: 'Yarn feeder wheel',
    itemId: 'SP-0022',
    manufacturerRef: 'MC-YFW-10',
  ),
  const SparePart(
    id: 'p3',
    machineId: 'm2',
    name: 'Pump seal kit',
    itemId: 'SP-0105',
    manufacturerRef: 'TH-PSK-07',
  ),
  const SparePart(
    id: 'p4',
    machineId: 'm5',
    name: 'Chain clip set (pin/clip)',
    itemId: 'SP-0210',
    manufacturerRef: 'MF-CLP-14',
  ),
  const SparePart(
    id: 'p5',
    machineId: 'm5',
    name: 'Burner nozzle',
    itemId: 'SP-0211',
    manufacturerRef: 'MF-BRN-03',
  ),
];

final demoManuals = <ManualDoc>[
  ManualDoc(
    id: 'man1',
    machineId: 'm1',
    title: 'Relanit 3.2 Mechanical Manual',
    category: ManualCategory.mechanical,
    fileUrl: '',
    uploadedAt: DateTime(2024, 3, 10),
  ),
  ManualDoc(
    id: 'man2',
    machineId: 'm1',
    title: 'Relanit 3.2 Electrical Schematics',
    category: ManualCategory.electrical,
    fileUrl: '',
    uploadedAt: DateTime(2024, 3, 10),
  ),
  ManualDoc(
    id: 'man3',
    machineId: 'm5',
    title: 'Montex 6500 Operation & Mechanical Manual',
    category: ManualCategory.mechanical,
    fileUrl: '',
    uploadedAt: DateTime(2024, 6, 2),
  ),
  ManualDoc(
    id: 'man4',
    machineId: 'm5',
    title: 'Montex 6500 Electrical Wiring Diagrams',
    category: ManualCategory.electrical,
    fileUrl: '',
    uploadedAt: DateTime(2024, 6, 2),
  ),
];

const _bullmerAssetDir = 'assets/checklist_photos/bullmer_pm';

/// The Bullmer autocutter 3-monthly PM template. Linked only to the
/// Bullmer machine (m4) — never auto-applied to other equipment.
///
/// Reference photos were extracted from the source PDF
/// ("PM 3 MONTH AUTOCUTTER .pdf"), matched to each row by its on-page
/// position. Two flags from that extraction, both needing an admin's
/// attention before this goes live:
///  - Item 12 (electrical cabinet dust) has no photo in the source PDF.
///  - Items 4 and 5 ("cylinder screw" / "drive motor belt") point at the
///    exact same embedded image — the source document appears to have
///    reused one photo for both rows rather than having two distinct
///    ones, so this is left in but flagged rather than guessed at.
final demoBullmerTemplate = ChecklistTemplate(
  id: 'tmpl-bullmer-pm',
  machineId: 'm4',
  docNumber: 'RTK/ENG/PM/CUTTING/01',
  version: 'V1_02.06.2026',
  title: 'Bullmer Autocutter - 3-Monthly Preventive Maintenance',
  approved: true,
  items: const [
    ChecklistTemplateItem(
        id: 'i1',
        order: 1,
        instruction: 'Verify the condition of belts on the cutting head.',
        referencePhotoUrl: '$_bullmerAssetDir/item1_belts_cutting_head.png'),
    ChecklistTemplateItem(
        id: 'i2',
        order: 2,
        instruction: 'Check the knife guide bearing and adjust if needed.',
        referencePhotoUrl: '$_bullmerAssetDir/item2_knife_guide_bearing.png'),
    ChecklistTemplateItem(
        id: 'i3',
        order: 3,
        instruction: 'Check the turning plate.',
        referencePhotoUrl: '$_bullmerAssetDir/item3_turning_plate.png'),
    ChecklistTemplateItem(
        id: 'i4',
        order: 4,
        instruction: 'Check the cylinder screw for abnormal wear.',
        referencePhotoUrl: '$_bullmerAssetDir/item4_cylinder_screw.png'),
    ChecklistTemplateItem(
        id: 'i5',
        order: 5,
        instruction: 'Check the drive motor belt.',
        referencePhotoUrl: '$_bullmerAssetDir/item5_drive_motor_belt.png'),
    ChecklistTemplateItem(
        id: 'i6',
        order: 6,
        instruction: 'Check drive motor alignment.',
        referencePhotoUrl: '$_bullmerAssetDir/item6_drive_motor_alignment.png'),
    ChecklistTemplateItem(
        id: 'i7',
        order: 7,
        instruction: 'Check the metal coupling on the X-axis drive.',
        referencePhotoUrl: '$_bullmerAssetDir/item7_x_axis_coupling.png'),
    ChecklistTemplateItem(
        id: 'i8',
        order: 8,
        instruction: 'Check the X-axis belts on both RHS and LHS.',
        referencePhotoUrl: '$_bullmerAssetDir/item8_x_axis_belts.png'),
    ChecklistTemplateItem(
        id: 'i9',
        order: 9,
        instruction: 'Check bearings and clean slide wagons on both RHS and LHS.',
        referencePhotoUrl: '$_bullmerAssetDir/item9_slide_wagon_bearings.png'),
    ChecklistTemplateItem(
        id: 'i10',
        order: 10,
        instruction: 'Check the chain, chain lock and chain tension.',
        referencePhotoUrl: '$_bullmerAssetDir/item10_chain_tension.png'),
    ChecklistTemplateItem(
        id: 'i11',
        order: 11,
        instruction: 'Check the joining coupling bearing.',
        referencePhotoUrl: '$_bullmerAssetDir/item11_joining_coupling_bearing.png'),
    // No reference photo available in the source PDF for this item.
    ChecklistTemplateItem(id: 'i12', order: 12, instruction: 'Remove accumulated dust from both electrical cabinets.'),
  ],
);

const _autocutterMonthlyDir = 'assets/checklist_photos/autocutter_monthly';

/// Bullmer Autocutter — weekly/monthly PM checklist (same machine as the
/// 3-monthly template above, but a different frequency/doc). All 8 items
/// matched a reference photo in the source PDF.
final demoAutocutterMonthlyTemplate = ChecklistTemplate(
  id: 'tmpl-autocutter-monthly',
  machineId: 'm4',
  docNumber: 'RTK/ENG/PM/CUTTING/01',
  version: 'V1_02.06.2026',
  title: 'Bullmer Autocutter - Weekly/Monthly Preventive Maintenance',
  approved: true,
  items: const [
    ChecklistTemplateItem(
        id: 'ac1',
        order: 1,
        instruction:
            'Run the Brush Cleaning function from the cutter control panel. Clean the vacuum filter and replace it if necessary.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item1_brush_cleaning_vacuum_filter.png'),
    ChecklistTemplateItem(
        id: 'ac2',
        order: 2,
        instruction: 'Clean the vacuum filter and replace it if necessary.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item2_clean_vacuum_filter.png'),
    ChecklistTemplateItem(
        id: 'ac3',
        order: 3,
        instruction: 'Inspect the sharpening device for abnormal movement or unusual noise.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item3_sharpening_device.png'),
    ChecklistTemplateItem(
        id: 'ac4',
        order: 4,
        instruction: 'Check the oil level and inspect for oil leaks.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item4_oil_level_leaks.png'),
    ChecklistTemplateItem(
        id: 'ac5',
        order: 5,
        instruction: 'Test all emergency stop (E-Stop) buttons.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item5_estop_buttons.png'),
    ChecklistTemplateItem(
        id: 'ac6',
        order: 6,
        instruction: 'Verify that all buttons on the cutter control panel operate correctly.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item6_control_panel_buttons.png'),
    ChecklistTemplateItem(
        id: 'ac7',
        order: 7,
        instruction: 'Inspect air hose pipes for leaks, cracks, or damage.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item7_air_hose_pipes.png'),
    ChecklistTemplateItem(
        id: 'ac8',
        order: 8,
        instruction: 'Remove accumulated dust in both electrical cabinet.',
        referencePhotoUrl: '$_autocutterMonthlyDir/item8_electrical_cabinet_dust.png'),
  ],
);

const _autospreaderMonthlyDir = 'assets/checklist_photos/autospreader_monthly';

/// Bullmer Autospreader — monthly PM checklist.
final demoAutospreaderMonthlyTemplate = ChecklistTemplate(
  id: 'tmpl-autospreader-monthly',
  machineId: 'm6',
  docNumber: 'RTK/ENG/PM/CUTTING/01',
  version: 'V1_02.06.2026',
  title: 'Bullmer Autospreader - Monthly Preventive Maintenance',
  approved: true,
  items: const [
    ChecklistTemplateItem(
        id: 'as1',
        order: 1,
        instruction: 'Check condition of encoder wheel.',
        referencePhotoUrl: '$_autospreaderMonthlyDir/item1_encoder_wheel.png'),
    ChecklistTemplateItem(
        id: 'as2',
        order: 2,
        instruction: 'Check condition of spring and emergency switch.',
        referencePhotoUrl: '$_autospreaderMonthlyDir/item2_spring_emergency_switch.png'),
    ChecklistTemplateItem(
        id: 'as3',
        order: 3,
        instruction: 'Check green belt for sliding rail.',
        referencePhotoUrl: '$_autospreaderMonthlyDir/item3_green_belt_sliding_rail.png'),
    ChecklistTemplateItem(
        id: 'as4',
        order: 4,
        instruction: 'Check lifting switch for roller is working.',
        referencePhotoUrl: '$_autospreaderMonthlyDir/item4_lifting_switch_roller.png'),
    ChecklistTemplateItem(
        id: 'as5',
        order: 5,
        instruction: 'Check sharpening motor for abnormal noise.',
        referencePhotoUrl: '$_autospreaderMonthlyDir/item5_sharpening_motor.png'),
    ChecklistTemplateItem(
        id: 'as6',
        order: 6,
        instruction: 'Check counter knife.',
        referencePhotoUrl: '$_autospreaderMonthlyDir/item6_counter_knife.png'),
  ],
);

const _autospreader3MonthDir = 'assets/checklist_photos/autospreader_3month';

/// Bullmer Autospreader — 3-monthly PM checklist.
final demoAutospreader3MonthTemplate = ChecklistTemplate(
  id: 'tmpl-autospreader-3month',
  machineId: 'm6',
  docNumber: 'RTK/ENG/PM/CUTTING/01',
  version: 'V1_02.06.2026',
  title: 'Bullmer Autospreader - 3-Monthly Preventive Maintenance',
  approved: true,
  items: const [
    ChecklistTemplateItem(
        id: 'as3m1',
        order: 1,
        instruction: 'Verify condition of slider and foam.',
        referencePhotoUrl: '$_autospreader3MonthDir/item1_slider_foam.png'),
    ChecklistTemplateItem(
        id: 'as3m2',
        order: 2,
        instruction: 'Check condition of chain and chain lock.',
        referencePhotoUrl: '$_autospreader3MonthDir/item2_chain_chain_lock.png'),
    ChecklistTemplateItem(
        id: 'as3m3',
        order: 3,
        instruction: 'Check the condition of upper chain wheel.',
        referencePhotoUrl: '$_autospreader3MonthDir/item3_upper_chain_wheel.png'),
    ChecklistTemplateItem(
        id: 'as3m4',
        order: 4,
        instruction: 'Check lifting motor and sprocket.',
        referencePhotoUrl: '$_autospreader3MonthDir/item4_lifting_motor_sprocket.png'),
    ChecklistTemplateItem(
        id: 'as3m5',
        order: 5,
        instruction: 'Check belt for cutting device movement.',
        referencePhotoUrl: '$_autospreader3MonthDir/item5_cutting_device_belt.png'),
    ChecklistTemplateItem(
        id: 'as3m6',
        order: 6,
        instruction: 'Clean chain and put oil.',
        referencePhotoUrl: '$_autospreader3MonthDir/item6_clean_chain_oil.png'),
  ],
);

const _bindingMonthlyDir = 'assets/checklist_photos/binding_monthly';

/// Binding Pissani — monthly PM checklist.
final demoBindingMonthlyTemplate = ChecklistTemplate(
  id: 'tmpl-binding-monthly',
  machineId: 'm7',
  docNumber: 'RTK/ENG/PM/CUTTING/01',
  version: 'V1_02.06.2026',
  title: 'Binding Pissani - Monthly Preventive Maintenance',
  approved: true,
  items: const [
    ChecklistTemplateItem(
        id: 'bm1',
        order: 1,
        instruction: 'Blade assembly plate.',
        referencePhotoUrl: '$_bindingMonthlyDir/item1_blade_assembly_plate.png'),
    ChecklistTemplateItem(
        id: 'bm2',
        order: 2,
        instruction: 'Check the condition of shaft and bearing for black rollers.',
        referencePhotoUrl: '$_bindingMonthlyDir/item2_shaft_bearing_black_rollers.png'),
    ChecklistTemplateItem(
        id: 'bm3',
        order: 3,
        instruction: 'Check the condition of upper variable pulley and nut.',
        referencePhotoUrl: '$_bindingMonthlyDir/item3_upper_variable_pulley_nut.png'),
    ChecklistTemplateItem(
        id: 'bm4',
        order: 4,
        instruction: 'Check the condition of lower variable pulley, nut and bearing.',
        referencePhotoUrl: '$_bindingMonthlyDir/item4_lower_variable_pulley_bearing.png'),
    ChecklistTemplateItem(
        id: 'bm5',
        order: 5,
        instruction: 'Check the belt for variable pulley.',
        referencePhotoUrl: '$_bindingMonthlyDir/item5_belt_variable_pulley.png'),
    ChecklistTemplateItem(
        id: 'bm6',
        order: 6,
        instruction: 'Check the condition of shaft and bearing.',
        referencePhotoUrl: '$_bindingMonthlyDir/item6_shaft_bearing.png'),
  ],
);

const _binding3MonthDir = 'assets/checklist_photos/binding_3month';

/// Binding Pissani — 3-monthly PM checklist. Items 1+2 share one source
/// photo, and items 4-6 share another — the original PDF appears to
/// reuse the same photo across several rows rather than having distinct
/// ones, flagged here rather than presented as verified per-item photos.
final demoBinding3MonthTemplate = ChecklistTemplate(
  id: 'tmpl-binding-3month',
  machineId: 'm7',
  docNumber: 'RTK/ENG/PM/CUTTING/01',
  version: 'V1_02.06.2026',
  title: 'Binding Pissani - 3-Monthly Preventive Maintenance',
  approved: false,
  items: const [
    ChecklistTemplateItem(
        id: 'b3m1',
        order: 1,
        instruction: 'Check the condition of the motor and for abnormal noise.',
        referencePhotoUrl: '$_binding3MonthDir/item1_motor_abnormal_noise.png'),
    ChecklistTemplateItem(
        id: 'b3m2',
        order: 2,
        instruction: 'Check the condition of the pulleys.',
        referencePhotoUrl: '$_binding3MonthDir/item2_pulleys.png'),
    ChecklistTemplateItem(
        id: 'b3m3',
        order: 3,
        instruction: 'Check the condition of both rollers.',
        referencePhotoUrl: '$_binding3MonthDir/item3_both_rollers.png'),
    ChecklistTemplateItem(
        id: 'b3m4',
        order: 4,
        instruction: 'Check the condition of both main belt.',
        referencePhotoUrl: '$_binding3MonthDir/item4_main_belt.png'),
    ChecklistTemplateItem(
        id: 'b3m5',
        order: 5,
        instruction: 'Check the condition of the variable pulley.',
        referencePhotoUrl: '$_binding3MonthDir/item5_variable_pulley.png'),
    ChecklistTemplateItem(
        id: 'b3m6',
        order: 6,
        instruction: 'Check the condition of shaft and pulleys.',
        referencePhotoUrl: '$_binding3MonthDir/item6_shaft_pulleys.png'),
    ChecklistTemplateItem(
        id: 'b3m7',
        order: 7,
        instruction: 'Check the condition of turning disc.',
        referencePhotoUrl: '$_binding3MonthDir/item7_turning_disc.png'),
  ],
);

final demoChecklistTemplates = <ChecklistTemplate>[
  demoBullmerTemplate,
  demoAutocutterMonthlyTemplate,
  demoAutospreaderMonthlyTemplate,
  demoAutospreader3MonthTemplate,
  demoBindingMonthlyTemplate,
  demoBinding3MonthTemplate,
];

/// Submitted checklist records. Starts empty; filled in as technicians
/// submit checklists during the demo.
final demoChecklistSubmissions = <ChecklistSubmission>[];

final demoMaintenanceRecords = <MaintenanceRecord>[
  MaintenanceRecord(
    id: 'r1',
    machineId: 'm1',
    pdfName: 'Monthly PM - October',
    fileUrl: '',
    maintenanceDate: DateTime(2026, 10, 15),
    uploadedByUid: demoTechnician.uid,
    uploadedByClockingCardId: demoTechnician.clockingCardId,
    uploadedByName: demoTechnician.name,
    uploadedAt: DateTime(2026, 10, 15, 14, 30),
    remarks: 'Replaced worn needle set.',
  ),
];
