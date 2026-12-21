@IsTest
public class RollupSummaryTest {
  @IsTest
  static void testBypassCustPermApiName() {
    LookupRollupSummary2__mdt rollup = new LookupRollupSummary2__mdt();
    rollup.BypassPermissionApiName__c = null;
    RollupSummary rs = new RollupSummary(rollup);
    Assert.areEqual(null, rs.BypassCustPermApiName);
    rollup.BypassPermissionApiName__c = 'Rollup1';
    rs = new RollupSummary(rollup);
    Assert.areEqual('Rollup1', rs.BypassCustPermApiName);

    rs.BypassCustPermApiName = 'Rollup2';
    Assert.areEqual('Rollup2', rs.BypassCustPermApiName);

    LookupRollupSummary__c rollupCO = new LookupRollupSummary__c();
    rs = new RollupSummary(rollupCO);
    Assert.areEqual(null, rs.BypassCustPermApiName);
    rs.BypassCustPermApiName = 'Rollup1';
    // we're not building support in the Custom Object rollup versions, setting the value is ignored
    Assert.areEqual(null, rs.BypassCustPermApiName);
  }

  @IsTest
  static void testCodePrefersTestCode2() {
    RollupSummary rs = new RollupSummary(
      new LookupRollupSummary2__mdt(
        TestCode__c = 'legacy',
        TestCode2__c = 'current'
      )
    );
    Assert.areEqual('current', rs.TestCode);
  }

  @IsTest
  static void testCodeFallsBackToLegacyWhenTestCode2Blank() {
    Assert.areEqual(
      'legacy',
      new RollupSummary(
          new LookupRollupSummary2__mdt(
            TestCode__c = 'legacy',
            TestCode2__c = null
          )
        )
        .TestCode
    );
    Assert.areEqual(
      'legacy',
      new RollupSummary(
          new LookupRollupSummary2__mdt(
            TestCode__c = 'legacy',
            TestCode2__c = '  '
          )
        )
        .TestCode
    );
    Assert.areEqual(
      null,
      new RollupSummary(new LookupRollupSummary2__mdt()).TestCode
    );
  }

  @IsTest
  static void testCodeSetterMovesValueToTestCode2() {
    RollupSummary rs = new RollupSummary(
      new LookupRollupSummary2__mdt(TestCode__c = 'legacy')
    );
    rs.TestCode = 'updated';
    Assert.areEqual('updated', rs.TestCode);
    Assert.areEqual('updated', rs.Record.get('TestCode2__c'));
    Assert.areEqual(null, rs.Record.get('TestCode__c'));
  }

  @IsTest
  static void testCodeCustomObjectUsesTestCode() {
    RollupSummary rs = new RollupSummary(
      new LookupRollupSummary__c(TestCode__c = 'code')
    );
    Assert.areEqual('code', rs.TestCode);
    rs.TestCode = 'updated';
    Assert.areEqual('updated', rs.Record.get('TestCode__c'));
  }

  @IsTest
  static void migrateCopiesCustomMetadataOnly() {
    LookupRollupSummary2__mdt mdt = new LookupRollupSummary2__mdt(
      DeveloperName = 'A',
      TestCode__c = 'legacy',
      Active__c = true
    );
    RollupSummary rs = new RollupSummary(mdt);
    Assert.isTrue(rs.Record !== mdt, 'Custom Metadata records are copied');
    Assert.areEqual(mdt, rs.Record, 'The copy has the same field values');
    rs.Active = false;
    Assert.areEqual(
      true,
      mdt.Active__c,
      'Setters do not change the caller record'
    );

    LookupRollupSummary__c co = new LookupRollupSummary__c();
    Assert.isTrue(
      new RollupSummary(co).Record === co,
      'Custom Object records are used as they are'
    );
  }

  @IsTest
  static void upgradeLegacyFieldsBeforeSave() {
    LookupRollupSummary2__mdt legacyOnly = new LookupRollupSummary2__mdt(
      DeveloperName = 'LegacyOnly',
      TestCode__c = 'legacy',
      RelationshipCriteria__c = 'Amount > 1'
    );
    LookupRollupSummary2__mdt both = new LookupRollupSummary2__mdt(
      DeveloperName = 'Both',
      TestCode__c = 'legacy',
      TestCode2__c = 'current',
      RelationshipCriteria__c = 'Amount > 1',
      RelationshipCriteria2__c = 'Amount > 2'
    );
    LookupRollupSummary2__mdt criteriaOnly = new LookupRollupSummary2__mdt(
      DeveloperName = 'CriteriaOnly',
      RelationshipCriteria__c = 'Amount > 1',
      TestCode2__c = 'current'
    );
    LookupRollupSummary2__mdt current = new LookupRollupSummary2__mdt(
      DeveloperName = 'Current',
      TestCode2__c = 'current',
      RelationshipCriteria2__c = 'Amount > 2'
    );
    LookupRollupSummary__c customObject = new LookupRollupSummary__c(
      TestCode__c = 'custom',
      RelationshipCriteria__c = 'Amount > 1'
    );
    List<SObject> records = new List<SObject>{
      legacyOnly,
      both,
      criteriaOnly,
      current,
      customObject
    };

    RollupSummary.upgradeLegacyFields(records);

    LookupRollupSummary2__mdt upgraded = (LookupRollupSummary2__mdt) records[0];
    Assert.areEqual('legacy', upgraded.TestCode2__c, 'Legacy test code moves');
    Assert.isNull(upgraded.TestCode__c);
    Assert.areEqual(
      'Amount > 1',
      upgraded.RelationshipCriteria2__c,
      'Legacy criteria moves'
    );
    Assert.isNull(upgraded.RelationshipCriteria__c);
    Assert.areEqual(
      'legacy',
      legacyOnly.TestCode__c,
      'The caller record is not changed'
    );
    Assert.areEqual('Amount > 1', legacyOnly.RelationshipCriteria__c);

    upgraded = (LookupRollupSummary2__mdt) records[1];
    Assert.areEqual(
      'current',
      upgraded.TestCode2__c,
      'Existing TestCode2 takes precedence'
    );
    Assert.isNull(upgraded.TestCode__c);
    Assert.areEqual(
      'Amount > 2',
      upgraded.RelationshipCriteria2__c,
      'Existing RelationshipCriteria2 takes precedence'
    );
    Assert.isNull(upgraded.RelationshipCriteria__c);

    upgraded = (LookupRollupSummary2__mdt) records[2];
    Assert.areEqual('Amount > 1', upgraded.RelationshipCriteria2__c);
    Assert.isNull(upgraded.RelationshipCriteria__c);
    Assert.areEqual('current', upgraded.TestCode2__c);
    Assert.isNull(upgraded.TestCode__c);

    Assert.isTrue(
      records[3] === current,
      'Records without legacy values are not copied'
    );
    Assert.isTrue(
      records[4] === customObject,
      'Custom Object records are not changed'
    );
    Assert.areEqual('Amount > 1', customObject.RelationshipCriteria__c);
    Assert.areEqual('custom', customObject.TestCode__c);
  }

  @IsTest
  static void nameSetsLabelForCustomMetadata() {
    RollupSummary rs = new RollupSummary(
      new LookupRollupSummary2__mdt(Label = 'Old')
    );
    rs.Name = 'New';
    Assert.areEqual('New', rs.Name);
    Assert.areEqual('New', ((LookupRollupSummary2__mdt) rs.Record).Label);
  }

  @IsTest
  static void toListWritableSkipsCopy() {
    LookupRollupSummary2__mdt mdt = new LookupRollupSummary2__mdt(
      DeveloperName = 'A'
    );
    List<SObject> records = new List<SObject>{ mdt };
    Assert.isTrue(
      RollupSummary.toList(records, true)[0].Record === mdt,
      'Writable records are wrapped as they are'
    );
    Assert.isTrue(
      RollupSummary.toList(records, false)[0].Record !== mdt,
      'Other records are copied'
    );
    Assert.isTrue(RollupSummary.toList(records)[0].Record !== mdt);
  }

  @IsTest
  static void wrappersUseIdentityInCollections() {
    LookupRollupSummary2__mdt mdt = new LookupRollupSummary2__mdt(
      DeveloperName = 'A'
    );
    RollupSummary a = new RollupSummary(mdt);
    RollupSummary b = new RollupSummary(mdt);
    Set<RollupSummary> summaries = new Set<RollupSummary>{ a };
    a.ChildObject = 'Account';
    Assert.isTrue(summaries.contains(a), 'A wrapper is found after it changes');
    Assert.isFalse(
      summaries.contains(b),
      'Another wrapper is a different item'
    );
  }

  @IsTest
  static void fieldErrorsUseCustomObjectFieldLabels() {
    LookupRollupSummary__c customObject = new LookupRollupSummary__c();
    RollupSummary custom = new RollupSummary(customObject);
    custom.Fields.RelationshipField.addError('bad field');
    RollupSummary mdt = new RollupSummary(new LookupRollupSummary2__mdt());
    mdt.Fields.RowLimit.addError('bad limit');

    String relationshipFieldLabel = Schema.LookupRollupSummary__c.RelationshipField__c.getDescribe()
      .getLabel();
    Assert.areEqual(
      new List<String>{ relationshipFieldLabel + ': bad field' },
      custom.Fields.Errors
    );
    Assert.areEqual(
      new List<String>{ 'bad field' },
      custom.Fields.RelationshipField.errors
    );
    Assert.isTrue(
      customObject.hasErrors(),
      'The Custom Object record has the error'
    );
    Assert.areEqual('bad field', customObject.getErrors()[0].getMessage());
    Assert.areEqual(
      new List<String>{
        String.valueOf(Schema.LookupRollupSummary__c.RelationshipField__c)
      },
      customObject.getErrors()[0].getFields()
    );
    Assert.areEqual(
      new List<String>{
        Schema.LookupRollupSummary__c.RowLimit__c.getDescribe().getLabel() +
        ': bad limit'
      },
      mdt.Fields.Errors
    );
  }
}
