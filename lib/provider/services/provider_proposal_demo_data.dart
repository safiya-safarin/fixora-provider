import '../../shared/models/rfq_details_model.dart';
import 'provider_demo_mode.dart';

/// Centralized Provider UI Demo Proposal Data Store.
/// Supplies coordinated, realistic demo proposal details for the Provider Proposal Detail screen
/// when [ProviderDemoMode.isEnabled] is true.
class ProviderProposalDemoData {
  /// Known demo proposal IDs recognized by Provider screens
  static const Set<String> _demoProposalIds = {
    'PROP-JOB-001',
    'PROP-JOB-002',
    'PROP-JOB-003',
    'PROP-JOB-004',
    'proj-preview-001',
    'proj-preview-002',
    'proj-preview-003',
    'proj-preview-004',
    'rfq-preview-001',
    'rfq-preview-002',
    'PROJ-TEST-1',
    'PROJ-RFQ-FLOW-1',
  };

  /// Returns whether the given [rfqId] is a recognized demo proposal identifier.
  static bool isDemoProposalId(String? rfqId) {
    if (rfqId == null || rfqId.isEmpty) return false;
    if (_demoProposalIds.contains(rfqId)) return true;
    final lower = rfqId.toLowerCase();
    return lower.startsWith('prop-') ||
        lower.startsWith('proj-preview') ||
        lower.startsWith('rfq-preview') ||
        lower.startsWith('job-');
  }

  /// Primary demo proposal: Commercial Office Cleaning (PROP-JOB-001)
  static RfqDetailsModel get officeCleaningProposal => RfqDetailsModel(
        rfqId: 'PROP-JOB-001',
        rfqNumber: '#PROP-2026-001',
        requestNumber: 'REQ-2026-001',
        companyName: 'ABC Hotel Group',
        companyEmail: 'operations@abchotelgroup.com',
        categoryName: 'Commercial Cleaning',
        projectTitle: 'Office Cleaning & Sanitization',
        description:
            'Comprehensive deep cleaning and multi-surface sanitization for executive office floors, boardrooms, washroom facilities, and communal workspaces.',
        amount: 540.0,
        currency: 'GBP',
        estimatedDuration: '5 Days',
        hourlyRate: 45.0,
        labourCost: 360.0,
        materialCost: 120.0,
        serviceCharge: 60.0,
        tax: 0.0,
        discount: 0.0,
        remarks: 'Fixed Price Commercial Contract',
        status: 'Active',
        sentAt: DateTime(2026, 10, 20, 9, 30),
        createdAt: DateTime(2026, 10, 20, 9, 30),
        updatedAt: DateTime(2026, 10, 22, 11, 0),
        location: '124 Victoria St, Westminster, London, SW1E 5JL',
        frequency: 'Scheduled Deep Clean',
        dateAndTime: DateTime(2026, 10, 24, 9, 0),
        budgetRange: '£500 - £750',
        requirements: const [
          'Commercial-grade HEPA extraction and carpet steam cleaning',
          'Executive desk, boardroom table, and ergonomic chair sanitization',
          'Restroom high-temperature steam descaling and restocking',
          'High-touch surface disinfection (door handles, switches, keypads)',
          'Waste sorting, recyclables processing, and confidential shredding clearance',
        ],
        attachments: [
          AttachmentModel(
            fileName: 'Office_Layout_Level3.pdf',
            fileType: 'pdf',
            fileSize: 2.4,
          ),
          AttachmentModel(
            fileName: 'Cleaning_Service_Scope.pdf',
            fileType: 'pdf',
            fileSize: 1.1,
          ),
          AttachmentModel(
            fileName: 'HSE_Risk_Assessment.pdf',
            fileType: 'pdf',
            fileSize: 1.8,
          ),
        ],
        companyDetails: const {
          'logo': null,
          'rating': '4.9',
          'reviewsCount': 128,
          'projectsCount': '250',
          'experience': '12+ Years',
          'insured': 'Insured',
          'responseTime': '2h Avg.',
          'isVerified': true,
          'verified': true,
        },
        projectDetails: const {
          'includedServices': [
            'Commercial Extraction Vacuums & Buffers',
            'Eco-friendly Anti-bacterial Detergents',
            'Dedicated Site Team Supervisor',
            'Digital Quality Sign-off Inspection',
          ],
          'siteAccess': 'Reception security desk (Visitor pass provided on arrival)',
          'workingHours': '09:00 AM - 05:00 PM',
        },
        quotationDetails: const {
          'pricingType': 'Fixed Price',
          'duration': '5 Days',
          'startDate': '24 Oct 2026',
          'paymentTerms': '100% on successful completion and sign-off',
          'validUntil': '30 Nov 2026',
        },
        timeline: const {
          'steps': [
            {
              'step': '1',
              'title': 'Proposal Created',
              'date': '20 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '2',
              'title': 'Availability Confirmed',
              'date': '22 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '3',
              'title': 'Work Scheduled',
              'date': '24 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '4',
              'title': 'Execution & Sign-off',
              'date': '29 Oct 2026',
              'isCompleted': false,
            },
          ],
        },
      );

  /// Secondary demo proposal: HVAC Maintenance (PROP-JOB-002)
  static RfqDetailsModel get hvacMaintenanceProposal => RfqDetailsModel(
        rfqId: 'PROP-JOB-002',
        rfqNumber: '#PROP-2026-002',
        requestNumber: 'REQ-2026-002',
        companyName: 'Global Property Management',
        companyEmail: 'facilities@globalprop.co.uk',
        categoryName: 'HVAC & Air Conditioning',
        projectTitle: 'Commercial HVAC Maintenance',
        description:
            'Bi-annual HVAC compressor overhaul, duct air filter replacements, coil sanitization, and refrigerant leak diagnostics across hotel building.',
        amount: 1450.0,
        currency: 'GBP',
        estimatedDuration: '3 Days',
        hourlyRate: 65.0,
        labourCost: 850.0,
        materialCost: 450.0,
        serviceCharge: 150.0,
        tax: 0.0,
        discount: 0.0,
        remarks: 'Commercial Fixed Price',
        status: 'Active',
        sentAt: DateTime(2026, 10, 21, 10, 0),
        createdAt: DateTime(2026, 10, 21, 10, 0),
        updatedAt: DateTime(2026, 10, 23, 14, 0),
        location: 'Manchester Centre, M1 4BT',
        frequency: 'Maintenance Contract',
        dateAndTime: DateTime(2026, 10, 26, 11, 30),
        budgetRange: '£1,200 - £1,800',
        requirements: const [
          'Full diagnostic test of rooftop chiller compressors',
          'Air handler unit filtration inspection and cartridge replacements',
          'Thermostatic expansion valve calibration across zones A-D',
          'Condensate drain line flush and biocide treatment',
        ],
        attachments: [
          AttachmentModel(
            fileName: 'HVAC_Schematic_2026.pdf',
            fileType: 'pdf',
            fileSize: 3.1,
          ),
          AttachmentModel(
            fileName: 'Filter_Specification_List.pdf',
            fileType: 'pdf',
            fileSize: 0.9,
          ),
        ],
        companyDetails: const {
          'logo': null,
          'rating': '4.8',
          'reviewsCount': 96,
          'projectsCount': '180',
          'experience': '15+ Years',
          'insured': 'Insured',
          'responseTime': '1h Avg.',
          'isVerified': true,
          'verified': true,
        },
        projectDetails: const {
          'includedServices': [
            'Certified F-Gas Diagnostic Tools',
            'OEM Replacement Filter Packs',
            'Lead Mechanical Engineer & Apprentice',
            'Full Commissioning Certificate',
          ],
          'siteAccess': 'Plant room access pass via Security Office',
          'workingHours': '08:00 AM - 04:30 PM',
        },
        quotationDetails: const {
          'pricingType': 'Fixed Price',
          'duration': '3 Days',
          'startDate': '26 Oct 2026',
          'paymentTerms': 'Payment due 14 days after sign-off',
          'validUntil': '15 Dec 2026',
        },
        timeline: const {
          'steps': [
            {
              'step': '1',
              'title': 'Proposal Created',
              'date': '21 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '2',
              'title': 'Availability Confirmed',
              'date': '23 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '3',
              'title': 'Work Scheduled',
              'date': '26 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '4',
              'title': 'Execution & Sign-off',
              'date': '29 Oct 2026',
              'isCompleted': false,
            },
          ],
        },
      );

  /// Tertiary demo proposal: Electrical Inspection (PROP-JOB-003)
  static RfqDetailsModel get electricalInspectionProposal => RfqDetailsModel(
        rfqId: 'PROP-JOB-003',
        rfqNumber: '#PROP-2026-003',
        requestNumber: 'REQ-2026-003',
        companyName: 'Westfield Properties Ltd',
        companyEmail: 'estates@westfieldproperties.co.uk',
        categoryName: 'Electrical Inspection',
        projectTitle: 'Commercial Electrical Testing & EICR',
        description:
            'Fixed wire testing, distribution board thermal imaging, and full Electrical Installation Condition Report (EICR) across office units.',
        amount: 850.0,
        currency: 'GBP',
        estimatedDuration: '2 Days',
        hourlyRate: 55.0,
        labourCost: 600.0,
        materialCost: 150.0,
        serviceCharge: 100.0,
        tax: 0.0,
        discount: 0.0,
        remarks: 'Commercial Fixed Price',
        status: 'Active',
        sentAt: DateTime(2026, 10, 22, 11, 0),
        createdAt: DateTime(2026, 10, 22, 11, 0),
        updatedAt: DateTime(2026, 10, 24, 15, 0),
        location: 'Westfield Shopping Centre, London, W12 7GF',
        frequency: 'Statutory Inspection',
        dateAndTime: DateTime(2026, 10, 27, 14, 0),
        budgetRange: '£750 - £1,000',
        requirements: const [
          'Full 100% fixed wire test across all distribution circuits',
          'Infrared thermographic survey of main switchboards',
          'Emergency lighting duration and battery discharge test',
          'Production of NIC/EIC accredited EICR certificate',
        ],
        attachments: [
          AttachmentModel(
            fileName: 'Single_Line_Diagram_2025.pdf',
            fileType: 'pdf',
            fileSize: 1.6,
          ),
        ],
        companyDetails: const {
          'logo': null,
          'rating': '5.0',
          'reviewsCount': 142,
          'projectsCount': '310',
          'experience': '18+ Years',
          'insured': 'Insured',
          'responseTime': '1h Avg.',
          'isVerified': true,
          'verified': true,
        },
        projectDetails: const {
          'includedServices': [
            'Calibrated Fluke MFT Testers',
            'FLIR Thermal Imaging Camera',
            'NICEIC Qualified Electrician',
            'Full Digital EICR Certificate',
          ],
          'siteAccess': 'Estates Office, Level 2',
          'workingHours': '14:00 - 20:00 (Out-of-hours testing)',
        },
        quotationDetails: const {
          'pricingType': 'Fixed Price',
          'duration': '2 Days',
          'startDate': '27 Oct 2026',
          'paymentTerms': '30 days net invoice',
          'validUntil': '31 Dec 2026',
        },
        timeline: const {
          'steps': [
            {
              'step': '1',
              'title': 'Proposal Created',
              'date': '22 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '2',
              'title': 'Availability Confirmed',
              'date': '24 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '3',
              'title': 'Work Scheduled',
              'date': '27 Oct 2026',
              'isCompleted': true,
            },
            {
              'step': '4',
              'title': 'Execution & Sign-off',
              'date': '29 Oct 2026',
              'isCompleted': false,
            },
          ],
        },
      );

  /// Retrieves a demo proposal detail by [rfqId].
  /// Matches known IDs to specific records and generates a coordinated fallback for any other ID.
  static RfqDetailsModel getProposalDetail(String rfqId) {
    switch (rfqId) {
      case 'PROP-JOB-002':
        return hvacMaintenanceProposal;
      case 'PROP-JOB-003':
        return electricalInspectionProposal;
      case 'PROP-JOB-001':
      default:
        // Return office cleaning proposal customized with the requested rfqId
        return officeCleaningProposal.copyWithId(rfqId);
    }
  }
}

extension RfqDetailsModelCopy on RfqDetailsModel {
  /// Helper to return a copy with a customized rfqId
  RfqDetailsModel copyWithId(String newId) {
    return RfqDetailsModel(
      rfqId: newId,
      rfqNumber: '#$newId',
      requestNumber: requestNumber,
      companyName: companyName,
      companyEmail: companyEmail,
      categoryName: categoryName,
      projectTitle: projectTitle,
      description: description,
      amount: amount,
      currency: currency,
      estimatedDuration: estimatedDuration,
      hourlyRate: hourlyRate,
      labourCost: labourCost,
      materialCost: materialCost,
      serviceCharge: serviceCharge,
      tax: tax,
      discount: discount,
      remarks: remarks,
      status: status,
      sentAt: sentAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      location: location,
      frequency: frequency,
      dateAndTime: dateAndTime,
      budgetRange: budgetRange,
      requirements: requirements,
      attachments: attachments,
      providerResponses: providerResponses,
      rfqDetails: rfqDetails,
      companyDetails: companyDetails,
      projectDetails: projectDetails,
      quotationDetails: quotationDetails,
      timeline: timeline,
    );
  }
}

