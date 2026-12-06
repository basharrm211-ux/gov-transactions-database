# Database Architecture & ERD Documentation

## 1. Tables Structure & Entities Breakdown

- **citizens (جدول المواطنين):**
  * Description: الكيان الأساسي المسجل لبيانات المواطنين مستخدمي النظام.
  * Key Fields: citizen_id (Primary Key), national_no (الرقم الوطني، فريد)، full_name, birth_date, phone, city, created_at.
  * Role: يمثل الهوية الرقمية للمواطن التي ترتبط بكافة المعاملات والطلبات المقدمة.

- **departments (جدول الأقسام والوزارات):**
  * Description: يمثل الأقسام الإدارية أو الجهات الحكومية المزودة للخدمات، ويدعم التسلسل الهرمي (قسم رئيسي وأقسام فرعية).
  * Key Fields: department_id (Primary Key), name (فريد)، parent_id (Self-FK، يمكن أن يكون NULL للقسم الرئيسي), created_at.
  * Role: تنظيم الخدمات المتاحة وتوزيع الموظفين والطلبات حسب الاختصاص الإداري.

- **employees (جدول الموظفين):**
  * Description: يتضمن كافة الحسابات والبيانات الوظيفية للموظفين والمديرين.
  * Key Fields: employee_id (Primary Key), department_id (FK), manager_id (Self-FK), full_name, job_title, email (فريد)، hire_date, salary, is_active.
  * Role: إدارة التسلسل الهرمي للموظفين والتحكم في إسناد المعاملات والخدمات لكل قسم.

- **transaction_types (جدول أنواع المعاملات والخدمات):**
  * Description: الدليل المرجعي لكافة أنواع الخدمات الإلكترونية المتاحة بالنظام.
  * Key Fields: type_id (Primary Key), department_id (FK), name, fee (الرسوم), sla_days (المدة الزمنية).
  * Constraints: الاسم فريد داخل القسم الواحد (department_id + name)، والرسوم لا تقل عن صفر، ومدة الإنجاز أكبر من صفر.
  * Role: تحدد تكلفة كل خدمة، القسم المسؤول عنها، والمهلة الزمنية المحددة لإنجازها.

- **transactions (جدول المعاملات الرئيسية):**
  * Description: السجل الرئيسي لكل طلب معاملة يتم إنشاؤه في النظام.
  * Key Fields: transaction_id (Primary Key), citizen_id (FK), type_id (FK), status_id (FK), assigned_to (FK للموظف المسؤول، يمكن أن يكون NULL), submitted_at, completed_at.
  * Constraints: تاريخ الإنجاز (completed_at) لا يمكن أن يسبق تاريخ التقديم (submitted_at).
  * Role: ربط طلب المواطن بنوع الخدمة والحالة الحالية للمعاملة والموظف المسؤول عنها.

- **statuses (جدول حالات المعاملة):**
  * Description: جدولة مرجعية لجميع الحالات التي يمكن أن تمر بها المعاملة.
  * Key Fields: status_id (Primary Key), name (مثال: قيد المعالجة، مكتملة، فريد)، is_final.
  * Role: توحيد مسميات المراحل وتحديد ما إذا كانت المعاملة وصلت لمرحلتها النهائية أم لا.

- **documents (جدول المرفقات والمستندات):**
  * Description: تخزين بيانات الملفات والوثائق المرفقة مع المعاملات.
  * Key Fields: document_id (Primary Key), transaction_id (FK), doc_name, file_path, uploaded_at.
  * Role: السماح برفع أكثر من وثيقة أو مستند لكل معاملة فردية.

- **payments (جدول المدفوعات والرسوم):**
  * Description: سجل المعاملات المالية الحاصلة على الخدمة.
  * Key Fields: payment_id (Primary Key), transaction_id (FK), amount, method (cash / card / online), paid_at.
  * Role: توثيق المبالغ المدفوعة، وطريقة الدفع، وتاريخ السداد.

- **transaction_history (سجل تتبع المعاملات):**
  * Description: سجل التتبع لتاريخ تغيرات حالة المعاملة.
  * Key Fields: history_id (Primary Key), transaction_id (FK), from_status_id (FK، NULL عند إنشاء المعاملة), to_status_id (FK), changed_by (FK للموظف الذي غيّر الحالة), changed_at, notes.
  * Role: حفظ الأرشيف الزمني لجميع التنقلات والتغيرات التي طرأت على حالة المعاملة، ومن قام بها.

---

## 2. Relationships & Cardinality

- **citizens ---> transactions (One-to-Many):**
  * الشرح: المواطن الواحد يستطيع تقديم عدة معاملات، بينما لا يمكن إنشاء معاملة إلا بوجود مواطن إلزامي مسبقًا.

- **departments ---> employees (One-to-Many):**
  * الشرح: القسم الواحد يضم مجموعة من الموظفين، والموظف يتبع لقسم واحد فقط.

- **departments ---> departments / Self Reference (One-to-Many):**
  * الشرح: القسم الرئيسي يمكن أن يضم عدة أقسام فرعية عبر parent_id، والقسم الفرعي يتبع لقسم رئيسي واحد على الأكثر.

- **employees ---> employees / Self Reference (One-to-Many):**
  * الشرح: الموظف يمكن أن يكون مديرًا لمجموعة موظفين، والموظف العادي يتبع لمدير واحد عبر manager_id.

- **departments ---> transaction_types (One-to-Many):**
  * الشرح: القسم الإداري يملك ويقدم أكثر من نوع معاملة، ولكن نوع المعاملة يتبع لقسم إداري واحد.

- **transaction_types ---> transactions (One-to-Many - Mandatory):**
  * الشرح: نوع الخدمة الواحد يمكن أن يُطلب في آلاف المعاملات، وكل معاملة يجب أن تحدد نوع الخدمة المطلوب إجبارياً.

- **statuses ---> transactions (One-to-Many - Mandatory):**
  * الشرح: الحالة الواحدة يمكن أن تنطبق على عدة معاملات، وكل معاملة لها حالة حالية واحدة إلزامية.

- **employees ---> transactions (One-to-Many - Optional):**
  * الشرح: الموظف الواحد يمكن أن تُسند له عدة معاملات عبر assigned_to، والمعاملة قد تكون غير مسندة لأحد (NULL) عند تقديمها.

- **transactions ---> documents (One-to-Many):**
  * الشرح: المعاملة الواحدة قد تتطلب مرفقاً واحداً أو عدة مرفقات ومستندات.

- **transactions ---> payments (One-to-Many):**
  * الشرح: المعاملة يمكن أن تتم لها عملية دفع واحدة أو عدة دفعات جزئية.

- **transactions ---> transaction_history (One-to-Many):**
  * الشرح: المعاملة الواحدة تمتلك سجلاً زمنياً متعدداً يوثق التغيرات الزمانية وحالاتها السابقة.

- **statuses ---> transaction_history (One-to-Many، مرتان):**
  * الشرح: كل سجل تتبع يشير إلى الحالة الجديدة عبر to_status_id وإلى الحالة السابقة عبر from_status_id (الأخيرة NULL عند إنشاء المعاملة).

- **employees ---> transaction_history (One-to-Many):**
  * الشرح: الموظف الواحد يمكن أن يغيّر حالة عدة معاملات، وكل تغيير يُسجل باسم الموظف الذي قام به عبر changed_by.
