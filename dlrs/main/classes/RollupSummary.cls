/**
 * Copyright (c), Andrew Fawcett
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without modification,
 *   are permitted provided that the following conditions are met:
 *
 * - Redistributions of source code must retain the above copyright notice,
 *      this list of conditions and the following disclaimer.
 * - Redistributions in binary form must reproduce the above copyright notice,
 *      this list of conditions and the following disclaimer in the documentation
 *      and/or other materials provided with the distribution.
 * - Neither the name of the Andrew Fawcett, nor the names of its contributors
 *      may be used to endorse or promote products derived from this software without
 *      specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
 *  ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 *  OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL
 *  THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 *  EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
 *  OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY
 *  OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 *  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 **/

/**
 * Wrapper class abstracts away from the underlying storage approached used for the rollup, this allows
 * for the tools domain and service layer logic to work regardless of how the rollup summary is stored.
 **/
public class RollupSummary {
  /**
   * Provides access to the wrapped SObject
   **/
  public SObject Record { get; private set; }

  /**
   * Provides a means to log field level errors against the wrapped record
   **/
  public RecordMetadata Fields {
    get {
      if (fieldsMetadata == null) {
        fieldsMetadata = new RecordMetadata(this);
      }
      return fieldsMetadata;
    }
  }

  private RecordMetadata fieldsMetadata;

  // The wrapped record as its concrete type: one of these is set, the other is null
  private LookupRollupSummary__c custObjRecord;
  private LookupRollupSummary2__mdt mdtRecord;

  /**
   * Record level error message
   **/
  public String Error { get; private set; }

  /**
   * Wraps the given LookupRollupSummary__c or LookupRollupSummary2__mdt
   **/
  public RollupSummary(SObject record) {
    this(record, false);
  }

  private RollupSummary(SObject record, Boolean recordIsWritable) {
    if (record instanceof LookupRollupSummary__c) {
      this.Record = record;
      this.custObjRecord = (LookupRollupSummary__c) record;
    } else {
      this.Record = recordIsWritable ? record : writableCopy(record);
      this.mdtRecord = (LookupRollupSummary2__mdt) this.Record;
    }
  }

  public String Id {
    get {
      return custObjRecord != null ? custObjRecord.Id : mdtRecord.Id;
    }
  }

  /**
   * The Custom Object's Name, or the Custom Metadata record's Label
   **/
  public String Name {
    get {
      return custObjRecord != null ? custObjRecord.Name : mdtRecord.Label;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.Name = value;
      } else {
        mdtRecord.Label = value;
      }
    }
  }

  public Boolean Active {
    get {
      return custObjRecord != null
        ? custObjRecord.Active__c
        : mdtRecord.Active__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.Active__c = value;
      } else {
        mdtRecord.Active__c = value;
      }
    }
  }

  public String AggregateOperation {
    get {
      return custObjRecord != null
        ? custObjRecord.AggregateOperation__c
        : mdtRecord.AggregateOperation__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.AggregateOperation__c = value;
      } else {
        mdtRecord.AggregateOperation__c = value;
      }
    }
  }

  public String AggregateResultField {
    get {
      return custObjRecord != null
        ? custObjRecord.AggregateResultField__c
        : mdtRecord.AggregateResultField__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.AggregateResultField__c = value;
      } else {
        mdtRecord.AggregateResultField__c = value;
      }
    }
  }

  public String BypassCustPermApiName {
    get {
      return mdtRecord != null ? mdtRecord.BypassPermissionApiName__c : null;
    }
    set {
      if (mdtRecord != null) {
        mdtRecord.BypassPermissionApiName__c = value;
      }
    }
  }

  public String CalculationMode {
    get {
      return custObjRecord != null
        ? custObjRecord.CalculationMode__c
        : mdtRecord.CalculationMode__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.CalculationMode__c = value;
      } else {
        mdtRecord.CalculationMode__c = value;
      }
    }
  }

  public String CalculationSharingMode {
    get {
      return custObjRecord != null
        ? custObjRecord.CalculationSharingMode__c
        : mdtRecord.CalculationSharingMode__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.CalculationSharingMode__c = value;
      } else {
        mdtRecord.CalculationSharingMode__c = value;
      }
    }
  }

  public String ChildObject {
    get {
      return custObjRecord != null
        ? custObjRecord.ChildObject__c
        : mdtRecord.ChildObject__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.ChildObject__c = value;
      } else {
        mdtRecord.ChildObject__c = value;
      }
    }
  }

  public String ConcatenateDelimiter {
    get {
      return custObjRecord != null
        ? custObjRecord.ConcatenateDelimiter__c
        : mdtRecord.ConcatenateDelimiter__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.ConcatenateDelimiter__c = value;
      } else {
        mdtRecord.ConcatenateDelimiter__c = value;
      }
    }
  }

  public String Description {
    get {
      return custObjRecord != null
        ? custObjRecord.Description__c
        : mdtRecord.Description__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.Description__c = value;
      } else {
        mdtRecord.Description__c = value;
      }
    }
  }

  public String FieldToAggregate {
    get {
      return custObjRecord != null
        ? custObjRecord.FieldToAggregate__c
        : mdtRecord.FieldToAggregate__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.FieldToAggregate__c = value;
      } else {
        mdtRecord.FieldToAggregate__c = value;
      }
    }
  }

  public String FieldToOrderBy {
    get {
      return custObjRecord != null
        ? custObjRecord.FieldToOrderBy__c
        : mdtRecord.FieldToOrderBy__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.FieldToOrderBy__c = value;
      } else {
        mdtRecord.FieldToOrderBy__c = value;
      }
    }
  }

  /**
   * The Custom Object's UniqueName__c, or the Custom Metadata record's DeveloperName
   **/
  public String UniqueName {
    get {
      return custObjRecord != null
        ? custObjRecord.UniqueName__c
        : mdtRecord.DeveloperName;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.UniqueName__c = value;
      } else {
        mdtRecord.DeveloperName = value;
      }
    }
  }

  public String ParentObject {
    get {
      return custObjRecord != null
        ? custObjRecord.ParentObject__c
        : mdtRecord.ParentObject__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.ParentObject__c = value;
      } else {
        mdtRecord.ParentObject__c = value;
      }
    }
  }

  public String RelationshipCriteria {
    get {
      if (custObjRecord != null) {
        return custObjRecord.RelationshipCriteria__c;
      }
      return String.isNotBlank(mdtRecord.RelationshipCriteria2__c)
        ? mdtRecord.RelationshipCriteria2__c
        : mdtRecord.RelationshipCriteria__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.RelationshipCriteria__c = value;
      } else {
        mdtRecord.RelationshipCriteria2__c = value;
        mdtRecord.RelationshipCriteria__c = null;
      }
    }
  }

  public String RelationshipCriteriaFields {
    get {
      return custObjRecord != null
        ? custObjRecord.RelationshipCriteriaFields__c
        : mdtRecord.RelationshipCriteriaFields__c;
    }
    set {
      String trimmed = value?.trim();
      if (custObjRecord != null) {
        custObjRecord.RelationshipCriteriaFields__c = trimmed;
      } else {
        mdtRecord.RelationshipCriteriaFields__c = trimmed;
      }
    }
  }

  public String RelationshipField {
    get {
      return custObjRecord != null
        ? custObjRecord.RelationshipField__c
        : mdtRecord.RelationshipField__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.RelationshipField__c = value;
      } else {
        mdtRecord.RelationshipField__c = value;
      }
    }
  }

  public String TestCode {
    get {
      if (custObjRecord != null) {
        return custObjRecord.TestCode__c;
      }
      return String.isNotBlank(mdtRecord.TestCode2__c)
        ? mdtRecord.TestCode2__c
        : mdtRecord.TestCode__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.TestCode__c = value;
      } else {
        mdtRecord.TestCode2__c = value;
        mdtRecord.TestCode__c = null;
      }
    }
  }

  public String TestCodeParent {
    get {
      return mdtRecord != null ? mdtRecord.TestCodeParent__c : null;
    }
    set {
      if (mdtRecord != null) {
        mdtRecord.TestCodeParent__c = value;
      }
    }
  }

  public Boolean TestCodeSeeAllData {
    get {
      return custObjRecord != null
        ? custObjRecord.TestCodeSeeAllData__c
        : mdtRecord.TestCodeSeeAllData__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.TestCodeSeeAllData__c = value;
      } else {
        mdtRecord.TestCodeSeeAllData__c = value;
      }
    }
  }

  public Boolean AggregateAllRows {
    get {
      return custObjRecord != null
        ? custObjRecord.AggregateAllRows__c
        : mdtRecord.AggregateAllRows__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.AggregateAllRows__c = value;
      } else {
        mdtRecord.AggregateAllRows__c = value;
      }
    }
  }

  public Decimal RowLimit {
    get {
      return custObjRecord != null
        ? custObjRecord.RowLimit__c
        : mdtRecord.RowLimit__c;
    }
    set {
      if (custObjRecord != null) {
        custObjRecord.RowLimit__c = value;
      } else {
        mdtRecord.RowLimit__c = value;
      }
    }
  }

  public void addError(String errorMessage) {
    // Store the error message
    this.Error = errorMessage;

    // For Custom Object backed Rollup Summaries utilise SObject.addError
    if (custObjRecord != null) {
      custObjRecord.addError(errorMessage);
    }
  }

  /**
   * Class exposes type safe instances of FieldData to capture errors
   **/
  public class RecordMetadata {
    public RollupSummary RollupSummary { get; private set; }

    public List<String> Errors { get; private set; }

    private RecordMetadata(RollupSummary rollupSummary) {
      this.RollupSummary = rollupSummary;
      this.Errors = new List<String>();
    }

    public final FieldData Active = new FieldData(
      this,
      LookupRollupSummary__c.Active__c
    );
    public final FieldData AggregateOperation = new FieldData(
      this,
      LookupRollupSummary__c.AggregateOperation__c
    );
    public final FieldData AggregateResultField = new FieldData(
      this,
      LookupRollupSummary__c.AggregateResultField__c
    );
    public final FieldData CalculationMode = new FieldData(
      this,
      LookupRollupSummary__c.CalculationMode__c
    );
    public final FieldData CalculationSharingMode = new FieldData(
      this,
      LookupRollupSummary__c.CalculationSharingMode__c
    );
    public final FieldData ChildObject = new FieldData(
      this,
      LookupRollupSummary__c.ChildObject__c
    );
    public final FieldData ConcatenateDelimiter = new FieldData(
      this,
      LookupRollupSummary__c.ConcatenateDelimiter__c
    );
    public final FieldData Description = new FieldData(
      this,
      LookupRollupSummary__c.Description__c
    );
    public final FieldData FieldToAggregate = new FieldData(
      this,
      LookupRollupSummary__c.FieldToAggregate__c
    );
    public final FieldData FieldToOrderBy = new FieldData(
      this,
      LookupRollupSummary__c.FieldToOrderBy__c
    );
    public final FieldData UniqueName = new FieldData(
      this,
      LookupRollupSummary__c.UniqueName__c
    );
    public final FieldData ParentObject = new FieldData(
      this,
      LookupRollupSummary__c.ParentObject__c
    );
    public final FieldData RelationshipCriteria = new FieldData(
      this,
      LookupRollupSummary__c.RelationshipCriteria__c
    );
    public final FieldData RelationshipCriteriaFields = new FieldData(
      this,
      LookupRollupSummary__c.RelationshipCriteriaFields__c
    );
    public final FieldData RelationshipField = new FieldData(
      this,
      LookupRollupSummary__c.RelationshipField__c
    );
    public final FieldData TestCode = new FieldData(
      this,
      LookupRollupSummary__c.TestCode__c
    );
    public final FieldData TestCodeSeeAllData = new FieldData(
      this,
      LookupRollupSummary__c.TestCodeSeeAllData__c
    );
    public final FieldData AggregateAllRows = new FieldData(
      this,
      LookupRollupSummary__c.AggregateAllRows__c
    );
    public final FieldData RowLimit = new FieldData(
      this,
      LookupRollupSummary__c.RowLimit__c
    );
  }

  /**
   * Class provides a wrapper around a given record field data, error messages
   **/
  public class FieldData {
    public RecordMetadata RecordMetadata { get; private set; }
    public List<String> errors { get; private set; }

    // The matching Custom Object field: its label names the field in error messages, and Custom Object
    // rollups have the error added to it
    private final Schema.SObjectField field;

    private FieldData(
      RecordMetadata recordMetadata,
      Schema.SObjectField field
    ) {
      this.RecordMetadata = recordMetadata;
      this.errors = new List<String>();
      this.field = field;
    }

    public void addError(String errorMessage) {
      this.errors.add(errorMessage);
      RecordMetadata.Errors.add(
        field.getDescribe().getLabel() + ': ' + errorMessage
      );

      // For Custom Object backed Rollup Summaries utilise SObject.addError
      LookupRollupSummary__c customObjectRecord = RecordMetadata.RollupSummary.custObjRecord;
      if (customObjectRecord != null) {
        customObjectRecord.addError(field, errorMessage);
      }
    }
  }

  public static List<RollupSummary> toList(List<SObject> records) {
    return toList(records, false);
  }

  /**
   * Wraps the given records. Pass recordsAreWritable = true for records that may be changed in place, such as
   * Custom Metadata records from SOQL, to skip copying them (getAll()/getInstance() records are read-only).
   **/
  public static List<RollupSummary> toList(
    List<SObject> records,
    Boolean recordsAreWritable
  ) {
    List<RollupSummary> summaries = new List<RollupSummary>();
    for (SObject record : records) {
      summaries.add(new RollupSummary(record, recordsAreWritable == true));
    }
    return summaries;
  }

  public static Map<String, RollupSummary> toMap(List<RollupSummary> records) {
    Map<String, RollupSummary> summariesById = new Map<String, RollupSummary>();
    for (RollupSummary record : records) {
      summariesById.put(record.Id, record);
    }
    return summariesById;
  }

  /**
   * Clones a Custom Metadata record so the setters can write to it: records from getAll()/getInstance() are read-only
   **/
  private static SObject writableCopy(SObject record) {
    return record.clone(true, true, true, true);
  }

  /**
   * Upgrades Custom Metadata records from the deprecated fields to their replacements, before they are saved or edited
   **/
  public static void upgradeLegacyFields(List<SObject> records) {
    for (Integer i = 0; i < records.size(); i++) {
      records[i] = upgradeLegacyFields(records[i]);
    }
  }

  /**
   * Returns an upgraded copy of the given Custom Metadata record (see upgradeLegacyFields(List<SObject>)), or the
   * record itself when it has nothing to upgrade or is not a Custom Metadata record
   **/
  public static SObject upgradeLegacyFields(SObject record) {
    if (!(record instanceof LookupRollupSummary2__mdt)) {
      return record;
    }
    LookupRollupSummary2__mdt rollup = (LookupRollupSummary2__mdt) record;
    if (
      String.isBlank(rollup.TestCode__c) &&
      String.isBlank(rollup.RelationshipCriteria__c)
    ) {
      return record;
    }
    LookupRollupSummary2__mdt upgraded = rollup.clone(true, true, true, true);
    if (String.isBlank(upgraded.TestCode2__c)) {
      upgraded.TestCode2__c = upgraded.TestCode__c;
    }
    upgraded.TestCode__c = null;
    if (String.isBlank(upgraded.RelationshipCriteria2__c)) {
      upgraded.RelationshipCriteria2__c = upgraded.RelationshipCriteria__c;
    }
    upgraded.RelationshipCriteria__c = null;
    return upgraded;
  }
}
