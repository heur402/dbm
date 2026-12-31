import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

class DbLocalizations {
  static const _kinyarwanda = <String, String>{
    'Good morning': 'Mwaramutse',
    'Good afternoon': 'Mwiriwe',
    'Good evening': 'Mwiriwe',
    'Home': 'Ahabanza',
    'Customers': 'Abakiriya',
    'Tariffs': 'Tarifu',
    'Reports': 'Raporo',
    'More': 'Ibindi',
    'Bottle Tracker': 'Amacupa',
    'Total Debt': 'Amadeni yose',
    'Total Paid': 'Ayishyuwe yose',
    'Remaining': 'Ayo bagusigayemo',
    'Balance': 'Asigaye',
    'Outstanding': 'Asigaye kwishyurwa',
    'Active': 'Bakora',
    'All': 'Byose',
    'Fully Paid': 'Yishyuwe yose',
    'Paid': 'Yishyuwe',
    'Quick Actions': 'Ibikorwa byihuse',
    'Add Customer': 'Ongeraho umukiriya',
    'New Debt': 'Ideni rishya',
    'Record Payment': 'Andika ubwishyu',
    'See All': 'Reba byose',
    'Outstanding Balances': 'Amadeni asigaye',
    'Recent Activity': 'Ibikorwa biheruka',
    'Search': 'Shakisha',
    'Search by name or phone...': 'Shakisha izina cyangwa telefoni...',
    'Search customers...': 'Shakisha abakiriya...',
    'Search customer...': 'Shakisha umukiriya...',
    'Search for a product...': 'Shakisha igicuruzwa...',
    'No customers yet': 'Nta bakiriya barimo',
    'No customers found': 'Nta bakiriya babonetse',
    'Add your first customer to get started.':
        'Ongeraho umukiriya wa mbere kugira ngo utangire.',
    'Welcome to DBM': 'Murakaza neza muri DBM',
    'Your professional debt management system.\nStart by adding your first customer.': 'Porogaramu igufasha gucunga amadeni.\nTangirira ku kongeramo umukiriya wa mbere.',
    'Add Your First Customer': 'Ongeraho umukiriya wa mbere',
    'Across {count} customers': 'Ku bakiriya {count}',
    'All time': 'Kuva yatangira',
    'Loading your dashboard...': 'Turimo gutegura ahabanza...',
    'Loading customers...': 'Turimo gufungura abakiriya...',
    'Preparing your data...': 'Turimo gutegura amakuru...',
    'Retry': 'Ongera ugerageze',
    'Cancel': 'Hagarika',
    'Confirm': 'Emeza',
    'Save': 'Bika',
    'Close': 'Funga',
    'Business': 'Ubucuruzi',
    'Business name': 'Izina ry\'ubucuruzi',
    'Currency': 'Ifaranga',
    'Language': 'Ururimi',
    'Preferences': 'Ibyo ukunda',
    'Date format': 'Uko itariki yandikwa',
    'Timezone': 'Igihe',
    'Data management': 'Gucunga amakuru',
    'Backup': 'Kora kopi y\'amakuru',
    'Create local backup': 'Bika kopi y\'amakuru kuri telefoni',
    'Restore': 'Subizaho amakuru',
    'Restore backup': 'Subizaho kopi y\'amakuru',
    'Manage archived records': 'Gucunga ibyahishwe',
    'Support': 'Ubufasha',
    'Help and instructions': 'Ubufasha n\'amabwiriza',
    'How to use DBM': 'Uko wakoresha DBM',
    'About DBM': 'Ibyerekeye DBM',
    'Select language': 'Hitamo ururimi',
    'Kinyarwanda': 'Ikinyarwanda',
    'English': 'Icyongereza',
    'Edit Customer': 'Hindura umukiriya',
    'Full Name *': 'Amazina yose *',
    'Enter customer full name': 'Andika amazina y\'umukiriya',
    'Name is required': 'Andika izina',
    'Phone Number *': 'Nimero ya telefoni *',
    'Phone number is required': 'Andika nimero ya telefoni',
    'Address (optional)': 'Aderesi (si ngombwa)',
    'Notes (optional)': 'Icyitonderwa (si ngombwa)',
    'Any additional notes...': 'Andika ikindi cyitonderwa...',
    'Save Customer': 'Bika umukiriya',
    'Update Customer': 'Hindura umukiriya',
    'Customer added successfully': 'Umukiriya yongeweho neza',
    'Customer updated successfully': 'Amakuru y\'umukiriya yahinduwe neza',
    'Product name': 'Izina ry\'igicuruzwa',
    'Enter a product name': 'Andika izina ry\'igicuruzwa',
    'Unit': 'Igipimo',
    'Enter a unit': 'Andika igipimo',
    'Price per unit': 'Igiciro kuri buri gipimo',
    'Enter a valid price': 'Andika igiciro cyemewe',
    'Create New Version': 'Kora urutonde rushya rw\'ibiciro',
    'Products': 'Ibicuruzwa',
    'Add product': 'Ongeraho igicuruzwa',
    'Add Product': 'Ongeraho igicuruzwa',
    'Edit Product': 'Hindura igicuruzwa',
    'Version history': 'Urutonde rw\'ibiciro byabanje',
    'Previous prices': 'Ibiciro byabanje',
    'No tariff yet': 'Nta rutonde rw\'ibiciro rurimo',
    'Create your first tariff version.': 'Kora urutonde rwa mbere rw\'ibiciro.',
    'No products': 'Nta bicuruzwa birimo',
    'No products found': 'Nta bicuruzwa byabonetse',
    'No products in this version': 'Nta bicuruzwa biri muri uru rutonde',
    'Add products to this tariff.': 'Ongeraho ibicuruzwa kuri uru rutonde.',
    'Daily Business Report': 'Raporo y\'umunsi',
    'Customer Statement': 'Raporo y\'umukiriya',
    'Bottle Reports': 'Raporo z\'amacupa',
    'Today': 'Uyu munsi',
    'This week': 'Iki cyumweru',
    'This month': 'Uku kwezi',
    'Custom range': 'Hitamo igihe',
    'All classifications': 'Amoko yose',
    'All customers': 'Abakiriya bose',
    'Unclassified': 'Atashyizwe mu bwoko',
    'Given': 'Yatanzwe',
    'Returned': 'Yagaruwe',
    'Return Bottles': 'Subiza amacupa',
    'Give Bottles': 'Tanga amacupa',
    'Bottle class': 'Ubwoko bw\'icupa',
    'All classes': 'Amoko yose',
    'Number of bottles': 'Umubare w\'amacupa',
    'No outstanding bottles': 'Nta macupa asigaye',
    'Show all customers': 'Erekana abakiriya bose',
    'Includes customers with no bottles due':
        'Harimo n\'abakiriya badafite amacupa asigaye',
    'Customers with bottles due will appear here.':
        'Abakiriya bafite amacupa asigaye bazagaragara hano.',
    'Add a customer first, or change your search.':
        'Banza wongeremo umukiriya cyangwa uhindure ibyo washakishije.',
    'No bottle activity': 'Nta bikorwa by\'amacupa',
    'No bottle activity yet': 'Nta bikorwa by\'amacupa birimo',
    'Loading bottle records...': 'Turimo gufungura amakuru y\'amacupa...',
    'Bottle reports': 'Raporo z\'amacupa',
    'More settings and support': 'Ibindi, igenamiterere n\'ubufasha',
    'Last activity {date}': 'Igikorwa giheruka {date}',
    'Highest first': 'Arenze ayandi mbere',
    'Lowest first': 'Make mbere',
    'Sort highest outstanding first': 'Shyira menshi asigaye imbere',
    'Sort lowest outstanding first': 'Shyira make asigaye imbere',
    'Add a customer': 'Ongeraho umukiriya',
    'Add Another Bottle Class': 'Ongeraho ubundi bwoko bw\'icupa',
    'Transaction date': 'Itariki y\'igikorwa',
    'Add a short note': 'Ongeraho ibisobanuro bigufi',
    'Confirm Return': 'Emeza ko amacupa yagaruwe',
    'Confirm Bottles Given': 'Emeza amacupa yatanzwe',
    'Record bottles returned by a customer.':
        'Andika amacupa umukiriya yagaruye.',
    'Record the bottle classes and quantities given to a customer.':
        'Andika ubwoko n\'umubare w\'amacupa uhawe umukiriya.',
    'This customer could not be found. Return to the bottle list and select an active customer.': 'Uyu mukiriya ntiyabonetse. Subira ku rutonde rw\'amacupa uhitemo umukiriya ukora.',
    'Preparing bottle movement...': 'Turimo gutegura igikorwa cy\'amacupa...',
    'Archived Records': 'Ibyabitswe',
    'Debts': 'Amadeni',
    'Payments': 'Ubwishyu',
    'Loading archived records...': 'Turimo gufungura ibyabitswe...',
    'No archived customers': 'Nta bakiriya babitswe',
    'No archived debts': 'Nta madeni yabitswe',
    'No archived payments': 'Nta bwishyu bwabitswe',
    'Delete permanently': 'Siba burundu',
    'Help and Instructions': 'Ubufasha n\'amabwiriza',
    'Getting Started': 'Gutangira',
    'Managing Customers': 'Gucunga abakiriya',
    'Managing Tariffs': 'Gucunga ibiciro',
    'Recording New Debts': 'Kwandika amadeni mashya',
    'Recording Payments': 'Kwandika ubwishyu',
    'Understanding Reports': 'Gusobanukirwa raporo',
    'Generating PDF Documents': 'Gukora inyandiko za PDF',
    'Managing Archived Records': 'Gucunga ibyabitswe',
    'Tracking Bottles': 'Gukurikirana amacupa',
    'Data Management and Backup': 'Gucunga amakuru no kuyabika',
    'Application Settings': 'Igenamiterere rya porogaramu',
    'Open DBM, navigate the dashboard, and understand totals.':
        'Fungura DBM, urebe ahabanza kandi usobanukirwe n\'incamake.',
    'Add, edit, view, and manage customer records.':
        'Ongeraho, hindura, urebe kandi ucunge amakuru y\'abakiriya.',
    'Create and manage product or service tariffs.': 'Kora kandi ucunge urutonde rw\'ibiciro by\'ibicuruzwa cyangwa serivisi.',
    'Select a customer, add products, quantities, and save.':
        'Hitamo umukiriya, wongeremo ibicuruzwa n\'ingano, hanyuma ubike.',
    'Record payments and understand balances.':
        'Andika ubwishyu kandi umenye amafaranga asigaye.',
    'Review daily totals and customer statements.':
        'Reba incamake y\'umunsi na raporo z\'abakiriya.',
    'Preview, save, print, and share documents.':
        'Reba, bika, sohora kandi usangize abandi inyandiko.',
    'Restore or permanently delete archived records.':
        'Subizaho cyangwa usibe burundu amakuru yabitswe.',
    'Record bottles given to customers and track returns.':
        'Andika amacupa ahawe abakiriya kandi ukurikirane ayagaruwe.',
    'Create backups and restore local data safely.':
        'Kora kopi y\'amakuru kandi uyasubizeho mu buryo bwizewe.',
    'Configure the business name and preferences.':
        'Hindura izina ry\'ubucuruzi n\'ibyo ukunda.',
    'Open DBM and wait for your dashboard to load.':
        'Fungura DBM utegereze ko ahabanza hafunguka.',
    'Use the bottom navigation to open Home, Customers, Tariffs, Reports, or More.':
        'Koresha utubuto two hasi ufungure Ahabanza, Abakiriya, Tarifu, Raporo cyangwa Ibindi.',
    'Use the dashboard cards to see debt, payment, outstanding, and customer totals.':
        'Reba ku makarita yo ahabanza kugira ngo umenye amadeni, ubwishyu, asigaye n\'abakiriya.',
    'Open Customers and tap the person-add button.':
        'Fungura Abakiriya ukande ku kimenyetso cyo kongeraho umuntu.',
    'Enter the customer name and phone number.':
        'Andika izina n\'nimero ya telefoni by\'umukiriya.',
    'Open a customer to view, edit, add debts, record payments, or archive their record.':
        'Fungura umukiriya kugira ngo urebe cyangwa uhindure amakuru, wongere ideni, wandike ubwishyu cyangwa ubike amakuru ye.',
    'Open Tariffs to view the active tariff and products.':
        'Fungura Tarifu kugira ngo urebe urutonde rw\'ibiciro n\'ibicuruzwa bikora.',
    'Tap Add product to add a product or service and set its price.':
        'Kanda Ongeraho igicuruzwa kugira ngo wongeremo igicuruzwa cyangwa serivisi n\'igiciro cyabyo.',
    'Use Create New Version to keep older prices while preparing a new tariff.':
        'Koresha Kora urutonde rushya kugira ngo ubike ibiciro byabanje ukore urundi rutonde.',
    'Open a customer account or tap New Debt.':
        'Fungura konti y\'umukiriya cyangwa ukande ideni rishya.',
    'Select the customer and the tariff version.':
        'Hitamo umukiriya n\'urutonde rw\'ibiciro.',
    'Tap add beside products, then use plus or minus to change quantities.':
        'Kanda kongeraho iruhande rw\'ibicuruzwa, ukoresheho kongera cyangwa kugabanya ingano.',
    'Review the total and tap Save Debt.':
        'Reba igiteranyo ukande Bika ideni.',
    'Open the customer account and tap Payment.':
        'Fungura konti y\'umukiriya ukande Ubwishyu.',
    'Enter the amount and optional payment details.':
        'Andika amafaranga n\'andi makuru y\'ubwishyu niba ahari.',
    'Confirm the payment; the balance and dashboard update automatically.':
        'Emeza ubwishyu; amafaranga asigaye n\'ahabanza birivugurura.',
    'Open Reports and choose a daily report date.':
        'Fungura Raporo uhitemo itariki ya raporo y\'umunsi.',
    'Review debt totals, payments received, and transaction references.':
        'Reba igiteranyo cy\'amadeni, ubwishyu bwakiriwe na nomero z\'ibikorwa.',
    'For a customer statement, select the customer and date range.':
        'Kugira ngo ubone raporo y\'umukiriya, hitamo umukiriya n\'igihe.',
    'Open the tariff, report, or customer statement screen.':
        'Fungura urutonde rw\'ibiciro, raporo cyangwa raporo y\'umukiriya.',
    'Tap the PDF or Print action and preview the document.':
        'Kanda PDF cyangwa Sohora urebe inyandiko mbere.',
    'Use Android print services to print or use Save to Documents.':
        'Koresha uburyo bwo gusohora bwa Android cyangwa Bika mu nyandiko.',
    'Share the PDF using the Android share menu when available.':
        'Sangiza abandi PDF ukoresheje uburyo bwo gusangiza bwa Android.',
    'Open More, then choose Archived records.':
        'Fungura Ibindi, uhitemo Ibyabitswe.',
    'Review customers, debts, or payments in their tabs.':
        'Reba abakiriya, amadeni cyangwa ubwishyu mu mapaji yabyo.',
    'Tap restore to return a record to its original section.':
        'Kanda Subizaho kugira ngo usubize amakuru aho yari ari.',
    'Permanent deletion requires confirmation and cannot be undone.':
        'Gusiba burundu bisaba kubyemeza kandi ntibishobora gusubizwa.',
    'Open Bottles from the bottom navigation or the bottle shortcut on Home.':
        'Fungura Amacupa ukoresheje utubuto two hasi cyangwa akamenyetso k\'amacupa kuri Ahabanza.',
    'Tap Give Bottles, choose a customer, then enter quantities by bottle class.':
        'Kanda Tanga amacupa, uhitemo umukiriya, wandike umubare kuri buri bwoko.',
    'Open a customer to review their bottle balances and activity history.':
        'Fungura umukiriya urebe amacupa asigaye n\'amateka y\'ibikorwa.',
    'Tap Return Bottles and enter the returned quantities. DBM prevents returning more than is owed.':
        'Kanda Subiza amacupa wandike ayagaruwe. DBM ntiyemera gusubiza arenze ayo umukiriya afitiye ideni.',
    'Open Bottle Reports to filter by date, class, or customer, then preview or save a PDF.':
        'Fungura Raporo z\'amacupa uhitemo itariki, ubwoko cyangwa umukiriya, hanyuma urebe cyangwa ubike PDF.',
    'Open More and choose Backup to create a shareable database backup.':
        'Fungura Ibindi uhitemo Kora kopi y\'amakuru kugira ngo uyisangize abandi.',
    'Store the backup in a safe place.':
        'Bika kopi y\'amakuru ahantu hatekanye.',
    'Use Restore only when you intend to replace current local data.':
        'Koresha Subizaho gusa igihe ushaka gusimbuza amakuru ari muri telefoni.',
    'Open More to view business settings.':
        'Fungura Ibindi urebe igenamiterere ry\'ubucuruzi.',
    'Tap Business name to update the name printed on documents.':
        'Kanda Izina ry\'ubucuruzi uhindure izina rigaragara ku nyandiko.',
    'Review archive and support options from the same screen.':
        'Reba uburyo bwo kubika amakuru n\'ubufasha kuri iyi paji.',
    'Amount Received': 'Amafaranga yakiriwe',
    'Payment Method': 'Uburyo bwo kwishyura',
    'Full Balance': 'Amafaranga yose asigaye',
    'Half': 'Kimwe cya kabiri',
    'Clear': 'Siba',
    'Reference (optional)': 'Nomero iranga ubwishyu (si ngombwa)',
    'e.g. MoMo transaction ID': 'Urugero: nomero ya MoMo',
    'Any notes...': 'Andika icyitonderwa...',
    'New Remaining Balance:': 'Amafaranga asigaye:',
    'Debt History': 'Amateka y\'amadeni',
    'No debts recorded': 'Nta madeni yanditswe',
    'Debt transactions will appear here.':
        'Amadeni yanditswe azagaragara hano.',
    'No payments yet': 'Nta bwishyu burimo',
    'Payment records will appear here.':
        'Ubwishyu bwanditswe buzagaragara hano.',
    'Add Debt': 'Ongeraho ideni',
    'Payment': 'Ubwishyu',
    'Statement PDF': 'Raporo ya PDF',
    'Preview and Print': 'Reba kandi usohore',
    'Save PDF': 'Bika PDF',
    'Archive Customer': 'Bika umukiriya mu byahishwe',
    'No tariff versions available. Create one in the Tariffs tab.':
        'Nta rutonde rw\'ibiciro ruhari. Rukore muri Tarifu.',
    'Select a tariff version first': 'Banza uhitemo urutonde rw\'ibiciro',
    'Selected Products': 'Ibicuruzwa byatoranyijwe',
    'Tariff Version': 'Urutonde rw\'ibiciro',
    'Select Customer': 'Hitamo umukiriya',
    'Change': 'Hindura',
    'TOTAL': 'YOSE hamwe',
    'Version {number}': 'Urutonde {number}',
    'Customer: {name}': 'Umukiriya: {name}',
    'Tariff: Version {number}': 'Ibiciro: Urutonde {number}',
    'Backup restored successfully': 'Kopi y\'amakuru yasubijweho neza',
    'Continue': 'Komeza',
    'Unknown': 'Kitazwi',
    'Debt recorded for {name}': 'Ideni ryanditswe kuri {name}',
    'Payment from {name}': 'Ubwishyu bwa {name}',
    'Please select a customer': 'Hitamo umukiriya',
    'Please select a tariff version': 'Hitamo urutonde rw\'ibiciro',
    'Please add at least one product': 'Ongeraho nibura igicuruzwa kimwe',
    'Amount must be greater than zero': 'Amafaranga agomba kurenga zeru',
    'Amount cannot exceed the outstanding balance of {amount}':
        'Amafaranga ntashobora kurenga asigaye kwishyurwa ya {amount}',
    'Payment recorded successfully': 'Ubwishyu bwanditswe neza',
    'Debt recorded successfully': 'Ideni ryanditswe neza',
    'New tariff version created': 'Urutonde rushya rw\'ibiciro rwakozwe',
    'Cash': 'Amafaranga mu ntoki',
    'Mobile Money': 'Mobile Money',
    'Bank Transfer': 'Kohereza kuri banki',
    'Bottle Account': 'Konti y\'amacupa',
    'Bottle balances': 'Imiterere y\'amacupa',
    'Classification': 'Ubwoko',
    'Total': 'Byose',
    'Bottle activity': 'Ibikorwa by\'amacupa',
    'Recorded bottles and returns will appear here.':
        'Amacupa yatanzwe n\'ayagaruwe azagaragara hano.',
    'Loading bottle account...': 'Turimo gufungura konti y\'amacupa...',
    'Reporting period': 'Igihe cya raporo',
    'Preparing bottle report...': 'Turimo gutegura raporo y\'amacupa...',
    'transactions': 'ibikorwa',
    'Preview / Print PDF': 'Reba / Sohora PDF',
    'No bottle activity in this period':
        'Nta bikorwa by\'amacupa muri iki gihe',
    'View bottle summaries, filter dates, and export PDF.':
        'Reba incamake y\'amacupa, hitamo amatariki kandi ukore PDF.',
    'Given in period': 'Yatanzwe muri iki gihe',
    'Customers holding': 'Abakiriya bafite amacupa',
    'Overall totals': 'Igiteranyo rusange',
    'Outstanding in this class': 'Asigaye muri ubu bwoko',
    'Current bottles outstanding': 'Amacupa asigaye ubu',
    'Remove bottle class': 'Kuraho ubu bwoko bw\'icupa',
    'Choose a customer first.': 'Banza uhitemo umukiriya.',
    'Every quantity must be a positive whole number.':
        'Buri mubare ugomba kuba umubare wuzuye urenze zeru.',
    'Enter a quantity for at least one bottle class.':
        'Andika umubare nibura ku bwoko bumwe bw\'icupa.',
    'Confirm bottle return': 'Emeza ko amacupa yagaruwe',
    'Confirm bottles given': 'Emeza amacupa yatanzwe',
    'Bottle return recorded.': 'Amacupa yagaruwe yanditswe.',
    'Bottles given recorded.': 'Amacupa yatanzwe yanditswe.',
    'Select customer': 'Hitamo umukiriya',
    'Choose from saved DBM customers': 'Hitamo mu bakiriya babitswe muri DBM',
    'Search name or phone': 'Shakisha izina cyangwa telefoni',
    'No customers found.': 'Nta bakiriya babonetse.',
    'Save DBM PDF': 'Bika PDF ya DBM',
    'Generated': 'Byakozwe',
    'Reporting date': 'Itariki ya raporo',
    'New debts': 'Amadeni mashya',
    'Payments received': 'Ubwishyu bwakiriwe',
    'Outstanding for selected day': 'Asigaye kwishyurwa kuri uyu munsi',
    'Debt transactions': 'Ibikorwa by\'amadeni',
    'Payment transactions': 'Ibikorwa by\'ubwishyu',
    'No debts recorded.': 'Nta madeni yanditswe.',
    'No payments recorded.': 'Nta bwishyu bwanditswe.',
    'Reference': 'Nomero iranga',
    'Time': 'Igihe',
    'Amount': 'Amafaranga',
    'Page {page} of {pages}': 'Urupapuro {page} kuri {pages}',
    'Tariff Document': 'Inyandiko y\'ibiciro',
    'Created': 'Byakozwe',
    'No products are available in this tariff.':
        'Nta bicuruzwa biri kuri uru rutonde rw\'ibiciro.',
    'Product / Service': 'Igicuruzwa / Serivisi',
    'Price': 'Igiciro',
    'Opening balance': 'Amafaranga yatangiranye',
    'Debt history': 'Amateka y\'amadeni',
    'No debts in this period.': 'Nta madeni muri iki gihe.',
    'Payment history': 'Amateka y\'ubwishyu',
    'No payments in this period.': 'Nta bwishyu muri iki gihe.',
    'Total debt': 'Amadeni yose',
    'Total paid': 'Ayishyuwe yose',
    'Remaining balance': 'Ayo bagusigayemo',
    'Period': 'Igihe',
    'Date': 'Itariki',
    'Class': 'Ubwoko',
    'Given (period)': 'Yatanzwe (iki gihe)',
    'Returned (period)': 'Yagaruwe (iki gihe)',
    'Holding': 'Ayafite',
    'Tariff v{number}': 'Ibiciro v{number}',
    'DBM currently records and displays all amounts in Rwandan francs (RWF).': 'DBM ibika kandi ikerekana amafaranga yose mu mafaranga y\'u Rwanda (RWF).',
    'Device local time': 'Igihe cya telefoni',
    'Dates use your device local time. Set your device timezone to Africa/Kigali for Kigali business time.': 'Amatariki akoresha igihe cya telefoni. Shyiraho Africa/Kigali kugira ngo ukoreshe igihe cy\'i Kigali.',
    'DBM is an offline-first debt management system. Version 1.0.0': 'DBM ni porogaramu icunga amadeni kandi ikora idakeneye interineti. Verisiyo 1.0.0',
    'Record debt of {amount} for {name}?':
        'Andika ideni rya {amount} rya {name}?',
    'Record payment of {amount} from {name}?':
        'Andika ubwishyu bwa {amount} bwa {name}?',
    'Could not save statement': 'Raporo ntiyabitswe',
    'PDF save was cancelled': 'Kubika PDF byahagaritswe',
    'Statement PDF saved successfully': 'Raporo ya PDF yabitswe neza',
    'PDF saved successfully': 'PDF yabitswe neza',
    'Customer statement PDF saved successfully':
        'Raporo y\'umukiriya ya PDF yabitswe neza',
    'Tariff PDF saved successfully': 'Raporo y\'ibiciro ya PDF yabitswe neza',
    'Could not save PDF: {error}': 'PDF ntiyabitswe: {error}',
    'Could not generate PDF: {error}': 'PDF ntiyakozwe: {error}',
    'Could not save customer statement: {error}':
        'Raporo y\'umukiriya ntiyabitswe: {error}',
    'Could not save statement: {error}': 'Raporo ntiyabitswe: {error}',
    'Could not save bottle report: {error}':
        'Raporo y\'amacupa ntiyabitswe: {error}',
    'Could not create bottle report: {error}':
        'Raporo y\'amacupa ntiyakozwe: {error}',
    'Delete customer permanently?': 'Siba umukiriya burundu?',
    'This permanently deletes {name} and all of their debt and payment records.':
        'Ibi bisiba burundu {name} n\'amadeni yose n\'ubwishyu bwe.',
    'Delete debt permanently?': 'Siba ideni burundu?',
    'Delete payment permanently?': 'Siba ubwishyu burundu?',
    'This cannot be undone.': 'Ibi ntibishobora gusubizwa inyuma.',
    'Delete Permanently': 'Siba burundu',
    'Archive': 'Bika mu byahishwe',
    'Delete customer': 'Siba umukiriya',
    'All products': 'Ibicuruzwa byose',
    'Save Changes': 'Bika impinduka',
    'Add customer': 'Ongeraho umukiriya',
    'Continue': 'Komeza',
    'Backup failed: {error}': 'Kopi ntiyakozwe: {error}',
    'Restore failed: {error}': 'Kugarura amakuru byanze: {error}',
    'More settings and support': 'Ibindi, igenamiterere n\'ubufasha',
    'No bottle transactions in this reporting period.':
        'Nta bikorwa by\'amacupa muri iki gihe cya raporo.',
    'Bottle summary': 'Incamake y\'amacupa',
    'Bottle transaction history': 'Amateka y\'ibikorwa by\'amacupa',
    'Date and time': 'Itariki n\'igihe',
    'Movement': 'Igikorwa',
    'Bottle details': 'Ibisobanuro by\'icupa',
    'Bottle Movement Report': 'Raporo y\'ibikorwa by\'amacupa',
    'Bottle Statement': 'Raporo y\'amacupa',
    'Select a topic from Help and Instructions.':
        'Hitamo umutwe mu Bufasha n\'amabwiriza.',
    'Restoring replaces all current local DBM data.':
        'Kugarura amakuru bisimbura amakuru yose ari muri DBM.',
  };

  static String translate(
    String value, {
    required String language,
    Map<String, Object?> arguments = const {},
  }) {
    var translated = language == SettingsProvider.kinyarwanda
        ? _kinyarwanda[value] ?? value
        : value;
    for (final entry in arguments.entries) {
      translated = translated.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return translated;
  }
}

extension DbLocalizationContext on BuildContext {
  String tr(String value, {Map<String, Object?> arguments = const {}}) =>
      DbLocalizations.translate(
        value,
        language: watch<SettingsProvider>().language,
        arguments: arguments,
      );

  String trCurrent(String value, {Map<String, Object?> arguments = const {}}) =>
      DbLocalizations.translate(
        value,
        language: read<SettingsProvider>().language,
        arguments: arguments,
      );
}
