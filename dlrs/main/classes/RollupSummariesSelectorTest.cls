@isTest
private with sharing class RollupSummariesSelectorTest {
  @isTest
  private static void selectAll_notForEdit_MDT() {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = mock;

    Test.startTest();

    List<RollupSummary> summaries = metadataSelector.selectAll();

    Test.stopTest();

    //No query rows exist in org and query invocations not called. Just check that correct method is used
    System.assert(
      mock.getLookupRollupSummariesNotForEditCalled,
      'No SOQL queries should have been used'
    );
  }

  @isTest
  private static void selectAll_ForEdit_MDT() {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(
      false,
      true
    );
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = mock;

    Test.startTest();

    List<RollupSummary> summaries = metadataSelector.selectAll();

    Test.stopTest();

    //No query rows exist in org and query invocations not called. Just check that correct method is used
    System.assert(
      mock.getLookupRollupSummariesForEditCalled,
      'SOQL queries should have been used'
    );
  }

  @isTest
  private static void selectAll_ForEdit_queryValidation_MDT() {
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = new RollupSummariesSelector.CustomMetadataSelector(
      false,
      true
    );

    System.QueryException unexpectedEx;
    Test.startTest();

    try {
      metadataSelector.selectAll();
    } catch (System.QueryException ex) {
      unexpectedEx = ex;
    }

    Test.stopTest();

    System.assertEquals(
      null,
      unexpectedEx,
      'SOQL query should not throw an exception'
    );
  }

  @isTest
  private static void selectActiveByUniqueName_notForEdit_MDT() {
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );
    Assert.areEqual(
      1,
      Limits.getQueries(),
      'Expected a single query against the custom object'
    );

    Test.startTest();

    List<RollupSummary> summaries = rollupSelector.selectActiveByUniqueName(
      new Set<String>{ 'A_Summary' }
    );

    Assert.areEqual(0, Limits.getQueries(), 'Expected no additional queries');
    Test.stopTest();
  }

  @isTest
  private static void selectActiveByUniqueName_ForEdit_MDT() {
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      true
    );
    Assert.areEqual(2, Limits.getQueries());

    Test.startTest();

    //There are no records in the database, just use an empty Set to check against query limits
    List<RollupSummary> summaries = rollupSelector.selectActiveByUniqueName(
      new Set<String>()
    );
    System.assertEquals(0, Limits.getQueries());
    Test.stopTest();
  }

  @isTest
  private static void selectActiveByChildObject_notForEdit_MDT() {
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );
    Assert.areEqual(
      1,
      Limits.getQueries(),
      'Expected a single query for SObjects'
    );
    Test.startTest();

    List<RollupSummary> summaries = rollupSelector.selectActiveByChildObject(
      RollupSummaries.CalculationMode.Realtime,
      new Set<String>()
    );
    Assert.areEqual(0, Limits.getQueries(), 'Expected no additional queries');

    Test.stopTest();
  }

  @isTest
  private static void selectActiveByChildObject_ForEdit_MDT() {
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      true
    );
    Assert.areEqual(
      2,
      Limits.getQueries(),
      'Expected a single query for SObjects'
    );

    Test.startTest();

    //There are no records in the database, just use an empty Set to check against query limits
    List<RollupSummary> summaries = rollupSelector.selectActiveByChildObject(
      RollupSummaries.CalculationMode.Realtime,
      new Set<String>()
    );
    Assert.areEqual(0, Limits.getQueries(), 'Expected no additional queries');
    Test.stopTest();
  }

  @isTest
  private static void selectByDeveloperName_notForEdit_MDT() {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = mock;

    Test.startTest();

    List<RollupSummary> summaries = metadataSelector.selectByDeveloperName(
      'A_Summary'
    );

    Test.stopTest();

    //No query rows exist in org and query invocations not called. Just check that correct method is used
    System.assert(
      mock.getLookupRollupSummaryByDeveloperNameOrIdCalled,
      'no SOQL queries should have been used'
    );
    System.assertEquals(
      'A_Summary',
      String.valueOf(summaries[0].record.get('DeveloperName')),
      'The summary with the specified developer name should be returned'
    );
  }

  @isTest
  private static void selectByDeveloperName_ForEdit_MDT() {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(
      false,
      true
    );
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = mock;

    Test.startTest();

    //There are no records in the database, just use an empty Set to check against query limits
    List<RollupSummary> summaries = metadataSelector.selectByDeveloperName(
      'A_Summary'
    );

    Test.stopTest();

    //No query rows exist in org and query invocations not called. Just check that correct method is used
    System.assert(
      mock.getLookupRollupSummariesForEditCalled,
      'SOQL queries should have been used'
    );
  }

  @isTest
  private static void selectByDeveloperName_ForEdit_queryValidation_MDT() {
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = new RollupSummariesSelector.CustomMetadataSelector(
      false,
      true
    );

    System.QueryException unexpectedEx;
    Test.startTest();

    try {
      metadataSelector.selectByDeveloperName('A_Summary');
    } catch (System.QueryException ex) {
      unexpectedEx = ex;
    }

    Test.stopTest();

    System.assertEquals(
      null,
      unexpectedEx,
      'SOQL query should not throw an exception'
    );
  }

  @isTest
  private static void selectById_notForEdit_MDT() {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);

    RollupSummariesSelector.setRollupCache(
      false,
      false,
      RollupSummary.toList(mock.summariesByDeveloperName.values())
    );

    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );
    String idVal = mock.summariesByDeveloperName.get('D_Summary').Id;

    Assert.areEqual(
      0,
      Limits.getQueries(),
      'Expected zero queries because there was a cache value available'
    );

    Test.startTest();

    List<RollupSummary> summaries = rollupSelector.selectById(
      new Set<String>{ idVal }
    );
    Assert.areEqual(
      0,
      Limits.getQueries(),
      'Expected no additional SOQL queries'
    );

    Test.stopTest();

    System.assertEquals(
      'D_Summary',
      String.valueOf(summaries[0].record.get('DeveloperName')),
      'The summary with the specified developer name should be returned'
    );
  }

  @isTest
  private static void selectById_ForEdit_MDT() {
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      true
    );
    Assert.areEqual(
      2,
      Limits.getQueries(),
      'Expected two SOQL queries for SObjects and MDT'
    );
    Test.startTest();

    //There are no records in the database, just use an empty Set to check against query limits
    List<RollupSummary> summaries = rollupSelector.selectById(
      new Set<String>{ '00X00000000000000D' }
    );
    Assert.areEqual(0, Limits.getQueries(), 'Expected no additional queries');

    Test.stopTest();
  }

  @isTest
  private static void forEdit_AfterForRead_ReusesCustomObjectRollups() {
    Test.startTest();
    new RollupSummariesSelector(false, false);
    Assert.areEqual(
      1,
      Limits.getQueries(),
      'forRead queries the custom object rollups (custom metadata comes from getAll())'
    );
    new RollupSummariesSelector(false, true);
    Assert.areEqual(
      2,
      Limits.getQueries(),
      'forEdit only queries the custom metadata rollups, reusing the cached custom object rollups'
    );
    new RollupSummariesSelector(true, true);
    Assert.areEqual(
      4,
      Limits.getQueries(),
      'Custom object rollups are cached per security setting'
    );
    Test.stopTest();
  }

  @isTest
  private static void selectById_ForEdit_queryValidation_MDT() {
    RollupSummariesSelector.CustomMetadataSelector metadataSelector = new RollupSummariesSelector.CustomMetadataSelector(
      false,
      true
    );

    System.QueryException unexpectedEx;
    Test.startTest();

    try {
      metadataSelector.selectById(new Set<String>{ '00X00000000000000D' });
    } catch (System.QueryException ex) {
      unexpectedEx = ex;
    }

    Test.stopTest();

    System.assertEquals(
      null,
      unexpectedEx,
      'SOQL query should not throw an exception'
    );
  }

  /**
   * Caches a forRead set where A_Summary's RelationshipCriteria2__c is truncated (as getAll() does)
   * and, optionally, a forEdit set holding the full value (as SOQL does)
   **/
  private static void setupTruncatedCaches(
    String fullCriteria,
    Boolean cacheForEdit
  ) {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);
    List<SObject> fullRecords = new List<SObject>();
    List<SObject> truncatedRecords = new List<SObject>();
    for (LookupRollupSummary2__mdt r : mock.summariesByDeveloperName.values()) {
      LookupRollupSummary2__mdt full = r.clone(true, true);
      LookupRollupSummary2__mdt truncated = r.clone(true, true);
      if (r.DeveloperName == 'A_Summary') {
        full.RelationshipCriteria2__c = fullCriteria;
        truncated.RelationshipCriteria2__c = fullCriteria.left(255);
      }
      fullRecords.add(full);
      truncatedRecords.add(truncated);
    }
    RollupSummariesSelector.setRollupCache(
      false,
      false,
      RollupSummary.toList(truncatedRecords)
    );
    if (cacheForEdit) {
      RollupSummariesSelector.setRollupCache(
        false,
        true,
        RollupSummary.toList(fullRecords)
      );
    }
  }

  @isTest
  private static void longCriteria_KeepsCustomObjectRollupWithSameUniqueName() {
    // Only the forRead rollups are cached: the selector upgrades to forEdit (querying the org's Custom Metadata)
    // because A_Summary's criteria may be truncated, then swaps in fully loaded Custom Metadata rollups by Id
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);
    LookupRollupSummary2__mdt truncated = mock.summariesByDeveloperName.get(
        'A_Summary'
      )
      .clone(true, true);
    truncated.RelationshipCriteria2__c = longCriteria().left(255);
    // a Custom Object rollup sharing the unique name (as a rollup migrated to Custom Metadata may)
    LookupRollupSummary__c customObject = new LookupRollupSummary__c(
      Id = LookupRollupSummary__c.SObjectType.getDescribe().getKeyPrefix() +
        '000000000001',
      UniqueName__c = 'A_Summary',
      Active__c = true
    );
    RollupSummariesSelector.setRollupCache(
      false,
      false,
      RollupSummary.toList(new List<SObject>{ customObject, truncated })
    );

    List<RollupSummary> summaries = new RollupSummariesSelector(false, false)
      .selectByUniqueName(new Set<String>{ 'A_Summary' });

    Assert.areEqual(2, summaries.size(), 'Both A_Summary rollups are returned');
    Assert.isTrue(
      summaries[0].Record === customObject,
      'The Custom Object rollup is kept'
    );
    Assert.isTrue(
      summaries[1].Record instanceof LookupRollupSummary2__mdt,
      'The Custom Metadata rollup is not replaced by the Custom Object rollup'
    );
  }

  private static RollupSummary findByUniqueName(
    List<RollupSummary> summaries,
    String uniqueName
  ) {
    for (RollupSummary rs : summaries) {
      if (rs.UniqueName == uniqueName) {
        return rs;
      }
    }
    return null;
  }

  private static String longCriteria() {
    return 'Amount > 1 AND '.repeat(30) + 'Amount > 0';
  }

  @isTest
  private static void selectActiveByChildObject_LongCriteria_UsesForEditCache() {
    String fullCriteria = longCriteria();
    setupTruncatedCaches(fullCriteria, true);
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );
    // created before the swap, should still pick up the fully loaded rollups
    RollupSummariesSelector earlierSelector = new RollupSummariesSelector(
      false,
      false
    );

    Test.startTest();
    List<RollupSummary> summaries = rollupSelector.selectActiveByChildObject(
      RollupSummaries.CalculationMode.Realtime,
      new Set<String>{ 'X' }
    );
    Assert.areEqual(0, Limits.getQueries(), 'forEdit cache should be reused');
    Test.stopTest();

    Assert.areEqual(
      fullCriteria,
      findByUniqueName(summaries, 'A_Summary').RelationshipCriteria
    );
    Assert.areEqual(
      fullCriteria,
      findByUniqueName(
          new RollupSummariesSelector(false, false).selectAll(),
          'A_Summary'
        )
        .RelationshipCriteria,
      'New selectors should use the fully loaded forEdit rollups'
    );
    Assert.areEqual(
      fullCriteria,
      earlierSelector.selectByUniqueName(new Set<String>{ 'A_Summary' })[0]
        .RelationshipCriteria
    );
  }

  @isTest
  private static void selectById_LongCriteria_UsesForEditCache() {
    String fullCriteria = longCriteria();
    setupTruncatedCaches(fullCriteria, true);
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );

    Test.startTest();
    List<RollupSummary> summaries = rollupSelector.selectById(
      new Set<String>{ 'A_Summary' }
    );
    Test.stopTest();

    Assert.areEqual(1, summaries.size());
    Assert.areEqual(fullCriteria, summaries[0].RelationshipCriteria);
  }

  @isTest
  private static void selectByUniqueName_LongCriteria_BuildsForEditCache() {
    setupTruncatedCaches(longCriteria(), false);
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );

    Test.startTest();
    rollupSelector.selectByUniqueName(new Set<String>{ 'A_Summary' });
    Assert.areEqual(
      1,
      Limits.getQueries(),
      'forEdit cache should only query custom metadata, reusing the loaded custom object rollups'
    );
    rollupSelector.selectByUniqueName(new Set<String>{ 'A_Summary' });
    new RollupSummariesSelector(false, true).selectAll();
    Assert.areEqual(
      1,
      Limits.getQueries(),
      'Later calls should be served from the rebuilt caches'
    );
    Test.stopTest();
  }

  @isTest
  private static void selectActiveByChildObject_LongCriteriaOnOtherObject_NoReload() {
    // B_Summary (child Y) may be truncated, the rollups on child X are not
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);
    mock.summariesByDeveloperName.get('B_Summary')
      .RelationshipCriteria2__c = longCriteria().left(255);
    mock.summariesByDeveloperName.get('A_Summary')
      .RelationshipCriteria2__c = 'Amount > 0';
    RollupSummariesSelector.setRollupCache(
      false,
      false,
      RollupSummary.toList(mock.summariesByDeveloperName.values())
    );
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );

    Test.startTest();
    List<RollupSummary> summaries = rollupSelector.selectActiveByChildObject(
      new List<RollupSummaries.CalculationMode>{
        RollupSummaries.CalculationMode.Realtime,
        RollupSummaries.CalculationMode.Developer
      },
      new Set<String>{ 'X' }
    );
    Assert.areEqual(
      0,
      Limits.getQueries(),
      'Long criteria on another child object should not trigger a SOQL reload'
    );
    Assert.areEqual(
      new Set<String>{ 'A_Summary', 'D_Summary' },
      uniqueNamesOf(summaries)
    );
    Assert.areEqual(
      'Amount > 0',
      findByUniqueName(summaries, 'A_Summary').RelationshipCriteria
    );

    // the object with the long criteria does reload
    rollupSelector.selectActiveByChildObject(
      RollupSummaries.CalculationMode.Developer,
      new Set<String>{ 'Y' }
    );
    Assert.areEqual(
      1,
      Limits.getQueries(),
      'Long criteria on the selected child object should reload the custom metadata'
    );
    Test.stopTest();
  }

  @isTest
  private static void longCriteria_ReloadsFromExactlyTruncatedLength() {
    // getAll() returns a truncated value as exactly its first 255 characters
    Assert.areEqual(255, RollupSummariesSelector.LONG_TEXT_RELOAD_THRESHOLD);
    for (Integer length : new List<Integer>{ 254, 255 }) {
      RollupSummariesSelector.clearRollupCache();
      MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(
        false
      );
      // trailing whitespace is kept by the truncation, so it counts towards the length
      mock.summariesByDeveloperName.get('A_Summary')
        .RelationshipCriteria2__c = 'Amount > 0 AND'.rightPad(length);
      RollupSummariesSelector.setRollupCache(
        false,
        false,
        RollupSummary.toList(mock.summariesByDeveloperName.values())
      );
      Integer queriesBefore = Limits.getQueries();

      new RollupSummariesSelector(false, false)
        .selectByUniqueName(new Set<String>{ 'A_Summary' });

      Assert.areEqual(
        length == 255 ? 1 : 0,
        Limits.getQueries() - queriesBefore,
        'A ' +
          length +
          ' character criteria ' +
          (length == 255 ? 'may be truncated and reloads' : 'is complete')
      );
    }
  }

  @isTest
  private static void selectByUniqueName_ShortCriteria_NoReload() {
    MockedCustomMetadataSelector mock = new MockedCustomMetadataSelector(false);
    mock.summariesByDeveloperName.get('A_Summary')
      .RelationshipCriteria2__c = 'Amount > 0';
    RollupSummariesSelector.setRollupCache(
      false,
      false,
      RollupSummary.toList(mock.summariesByDeveloperName.values())
    );
    RollupSummariesSelector rollupSelector = new RollupSummariesSelector(
      false,
      false
    );

    Test.startTest();
    List<RollupSummary> summaries = rollupSelector.selectActiveByUniqueName(
      new Set<String>{ 'A_Summary' }
    );
    Assert.areEqual(
      0,
      Limits.getQueries(),
      'Short criteria should not trigger a SOQL reload'
    );
    Test.stopTest();

    Assert.areEqual('Amount > 0', summaries[0].RelationshipCriteria);
  }

  @isTest
  private static void relationshipCriteria_PrefersLongField() {
    RollupSummary rs = new RollupSummary(
      new LookupRollupSummary2__mdt(
        RelationshipCriteria__c = 'short',
        RelationshipCriteria2__c = 'long'
      )
    );
    Assert.areEqual('long', rs.RelationshipCriteria);

    RollupSummary legacy = new RollupSummary(
      new LookupRollupSummary2__mdt(RelationshipCriteria__c = 'short')
    );
    Assert.areEqual('short', legacy.RelationshipCriteria);
  }

  private static Set<String> uniqueNamesOf(List<RollupSummary> summaries) {
    Set<String> names = new Set<String>();
    for (RollupSummary summary : summaries) {
      names.add(summary.UniqueName);
    }
    return names;
  }

  private class MockedCustomMetadataSelector extends RollupSummariesSelector.CustomMetadataSelector {
    Boolean getLookupRollupSummariesForEditCalled = false;
    Boolean getLookupRollupSummariesNotForEditCalled = false;
    Boolean getLookupRollupSummaryByDeveloperNameOrIdCalled = false;
    String prefix = LookupRollupSummary2__mdt.sObjectType.getDescribe()
      .getKeyPrefix();
    Map<String, LookupRollupSummary2__mdt> summariesByDeveloperName = new Map<String, LookupRollupSummary2__mdt>{
      'D_Summary' => new LookupRollupSummary2__mdt(
        Id = prefix + '00000000000000D',
        Label = 'D Summary',
        DeveloperName = 'D_Summary',
        ParentObject__c = 'A',
        ChildObject__c = 'X',
        RelationshipField__c = '1',
        CalculationMode__c = 'Realtime',
        Active__c = true
      ),
      'A_Summary' => new LookupRollupSummary2__mdt(
        Id = prefix + '00000000000000A',
        Label = 'A Summary',
        DeveloperName = 'A_Summary',
        ParentObject__c = 'B',
        ChildObject__c = 'X',
        RelationshipField__c = '1',
        CalculationMode__c = 'Realtime',
        Active__c = true
      ),
      'C_Summary' => new LookupRollupSummary2__mdt(
        Id = prefix + '00000000000000C',
        Label = 'C Summary',
        DeveloperName = 'C_Summary',
        ParentObject__c = 'A',
        ChildObject__c = 'Y',
        RelationshipField__c = '2',
        CalculationMode__c = 'Realtime',
        Active__c = false
      ),
      'B_Summary' => new LookupRollupSummary2__mdt(
        Id = prefix + '00000000000000B',
        Label = 'B Summary',
        DeveloperName = 'B_Summary',
        ParentObject__c = 'B',
        ChildObject__c = 'Y',
        RelationshipField__c = '2',
        CalculationMode__c = 'Developer',
        Active__c = true
      ),
      'E_Summary' => new LookupRollupSummary2__mdt(
        Id = prefix + '00000000000000E',
        Label = 'E Summary',
        DeveloperName = 'E_Summary',
        ParentObject__c = 'B',
        ChildObject__c = 'Z',
        RelationshipField__c = '3',
        CalculationMode__c = 'Process_Builder',
        Active__c = true
      )
    };

    Map<String, LookupRollupSummary2__mdt> summariesById = new Map<String, LookupRollupSummary2__mdt>{
      summariesByDeveloperName.get('D_Summary')
        .Id => summariesByDeveloperName.get('D_Summary'),
      summariesByDeveloperName.get('A_Summary')
        .Id => summariesByDeveloperName.get('A_Summary'),
      summariesByDeveloperName.get('C_Summary')
        .Id => summariesByDeveloperName.get('C_Summary'),
      summariesByDeveloperName.get('B_Summary')
        .Id => summariesByDeveloperName.get('B_Summary'),
      summariesByDeveloperName.get('E_Summary')
        .Id => summariesByDeveloperName.get('E_Summary')
    };

    public MockedCustomMetadataSelector(boolean enforceSecurity) {
      super(enforceSecurity);
    }

    private MockedCustomMetadataSelector(
      boolean enforceSecurity,
      boolean forEdit
    ) {
      super(enforceSecurity, forEdit);
    }

    protected override List<SObject> queryLookupRollupSummaries(
      String query,
      Map<String, Object> bindVariables
    ) {
      this.getLookupRollupSummariesForEditCalled = true;
      return this.summariesByDeveloperName.values();
    }

    protected override List<SObject> getLookupRollupSummaries() {
      this.getLookupRollupSummariesNotForEditCalled = true;
      return this.summariesByDeveloperName.values();
    }

    protected override SObject getLookupRollupSummaryByDeveloperNameOrId(
      String developerNameOrId
    ) {
      this.getLookupRollupSummaryByDeveloperNameOrIdCalled = true;
      if (this.summariesByDeveloperName.get(developerNameOrId) != null) {
        return this.summariesByDeveloperName.get(developerNameOrId);
      } else if (this.summariesById.get(developerNameOrId) != null) {
        return this.summariesById.get(developerNameOrId);
      } else {
        return null;
      }
    }
  }
}
